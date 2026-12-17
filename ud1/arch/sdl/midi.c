/* Music: HMP songs converted to standard MIDI and played by SDL_mixer */

#include <stdlib.h>
#include <stdio.h>
#include <string.h>

#include "types.h"
#include "mono.h"
#include "cfile.h"
#include "digi.h"

#include "sdlarch.h"
#pragma pack(push)
#pragma pack()
#include <SDL_mixer.h>
#pragma pack(pop)

int digi_midi_type					= 0;			// Midi driver type
int digi_midi_port					= 0;			// Midi driver port
int midi_volume						= 128/2;		// Max volume
char digi_last_midi_song[16] = "";
char digi_last_melodic_bank[16] = "";
char digi_last_drum_bank[16] = "";

static Mix_Music *Song = NULL;

// A WAV song: data as SDL_LoadWAV gives it, resampled while it plays
static Uint8 *wav_data = NULL;
static SDL_AudioSpec wav_spec;
static int wav_frame_bytes, wav_frames, wav_pos, wav_loop, wav_gain;
static uint wav_frac, wav_step;		// wav_step: source frames per output frame, 16.16

extern void digi_mix_frames( Uint8 *stream, int *sum, int n );

//------------------------------------------------------------------------
// HMP to MIDI. HMP header: "HMIMIDIP", track count at 0x30, ticks per second
// at 0x38, tracks from 0x308: number, length with this 12 byte header, a word
// not needed here, events. Delta times are 7 bits per byte, low bits first, the
// last byte has bit 7 set. HMI loops from the first controller 110 to
// controller 111, forever, whatever the game asks.

#define HMP_TRACKS		0x308

static int hmp_loop_start, hmp_loop_end;

static int hmp_get32( ubyte *p )
{
	return p[0] | (p[1] << 8) | (p[2] << 16) | (p[3] << 24);
}

static ubyte *mid_put32( ubyte *q, int n )
{
	*q++ = n >> 24; *q++ = n >> 16; *q++ = n >> 8; *q++ = n;
	return q;
}

static ubyte *mid_put_delta( ubyte *q, int n )
{
	int shift;

	for ( shift = 21; shift > 0; shift -= 7 )
		if ( n >> shift )
			*q++ = 0x80 | ((n >> shift) & 0x7f);
	*q++ = n & 0x7f;
	return q;
}

// Finds the loop when q is NULL, else writes the events of the track to q.
// Returns the end of the written data, or NULL for a broken track.
static ubyte *hmp_track( ubyte *p, ubyte *end, ubyte *q )
{
	int tick = 0, last = 0, t, n, shift;
	int looped = hmp_loop_end > hmp_loop_start;
	ubyte status = 0, *ev;

	while ( p < end )	{
		for ( n = 0, shift = 0; p < end && shift < 28; shift += 7 )	{
			n |= (*p & 0x7f) << shift;
			if ( *p++ & 0x80 ) break;
		}
		tick += n;
		if ( p < end && *p & 0x80 )
			status = *p++;
		ev = p;
		if ( status == 0xff )	{
			ubyte *l = p + 1;

			// the length is a MIDI variable length number
			for ( n = 0; ; )	{
				if ( l >= end || n >> 21 ) return NULL;
				n = (n << 7) | (*l & 0x7f);
				if ( !(*l++ & 0x80) ) break;
			}
			if ( n > end - l ) return NULL;
			n += l - p;
		} else if ( status >= 0x80 && status < 0xf0 )
			n = (status & 0xe0) == 0xc0 ? 1 : 2;
		else
			return NULL;
		p += n;
		if ( p > end ) return NULL;
		if ( status == 0xff && ev[0] == 0x2f )
			break;

		if ( !q )	{
			if ( (status & 0xf0) == 0xb0 && ev[0] == 110 && hmp_loop_start < 0 )
				hmp_loop_start = tick;
			if ( (status & 0xf0) == 0xb0 && ev[0] == 111 && hmp_loop_end < 0 )
				hmp_loop_end = tick;
			continue;
		}
		// Meta events and the HMI controllers with data above 127 are not MIDI
		if ( status == 0xff || (ev[0] & 0x80) || (n == 2 && (ev[1] & 0x80)) )
			continue;
		t = tick;
		if ( looped )	{
			if ( t >= hmp_loop_end ) break;
			t = t > hmp_loop_start ? t - hmp_loop_start : 0;
		}
		q = mid_put_delta( q, t - last );
		last = t;
		*q++ = status;
		memcpy( q, ev, n );
		q += n;
	}
	if ( !q )
		return end;

	// timidity ends a song at its last event, so a note off marks the end
	t = looped ? hmp_loop_end - hmp_loop_start : tick;
	q = mid_put_delta( q, t > last ? t - last : 0 );
	*q++ = 0x80; *q++ = 0; *q++ = 0;
	*q++ = 0; *q++ = 0xff; *q++ = 0x2f; *q++ = 0;
	return q;
}

// Returns a malloc'd MIDI file, or NULL
static ubyte *hmp_to_mid( ubyte *hmp, int size, int *mid_size, int *looped )
{
	ubyte *mid, *q, *p, *track;
	int pass, i, ntracks, tps, len;

	if ( size < HMP_TRACKS || memcmp( hmp, "HMIMIDIP", 8 ) )
		return NULL;
	ntracks = hmp_get32( hmp + 0x30 );
	tps = hmp_get32( hmp + 0x38 );
	if ( ntracks < 1 || ntracks > 32 || tps < 1 || tps > 0x7fff )
		return NULL;

	// each event gains at most a status byte
	mid = malloc( 22 + 2 * size + ntracks * 16 );
	if ( !mid )
		return NULL;
	q = mid;
	hmp_loop_start = hmp_loop_end = -1;

	for ( pass = 0; pass < 2; pass++ )	{
		p = hmp + HMP_TRACKS;
		if ( pass )	{
			memcpy( q, "MThd", 4 );
			q = mid_put32( q + 4, 6 );
			*q++ = 0; *q++ = 1;
			*q++ = ntracks >> 8; *q++ = ntracks;
			*q++ = tps >> 8; *q++ = tps;
		}
		for ( i = 0; i < ntracks; i++ )	{
			if ( p + 12 > hmp + size || (len = hmp_get32( p + 4 )) < 12 || p + len > hmp + size )
				goto broken;
			if ( pass )	{
				memcpy( q, "MTrk", 4 );
				track = q + 8;
				q = track;
				if ( i == 0 )	{	// a quarter note lasts one second
					memcpy( q, "\0\xff\x51\x03\x0f\x42\x40", 7 );
					q += 7;
				}
				q = hmp_track( p + 12, p + len, q );
				if ( !q ) goto broken;
				mid_put32( track - 4, q - track );
			} else if ( !hmp_track( p + 12, p + len, NULL ) )
				goto broken;
			p += len;
		}
	}
	*mid_size = q - mid;
	*looped = hmp_loop_end > hmp_loop_start;
	return mid;

broken:
	free( mid );
	return NULL;
}

//------------------------------------------------------------------------

static int wav_sample( Uint8 *p )
{
	return wav_spec.format == AUDIO_U8 ? (*p - 128) << 8 : (Sint16)(p[0] | (p[1] << 8));
}

// Takes the place of SDL_mixer's music player while a WAV song plays
static void wav_mix( void *udata, Uint8 *stream, int len )
{
	static int sum[1024*2];
	int freq, channels, frame_bytes, n, i;
	Uint16 format;
	Uint8 *p;

	udata = udata;
	Mix_QuerySpec( &freq, &format, &channels );
	frame_bytes = channels * (format & 0xff) / 8;

	while ( (n = len / frame_bytes) > 0 && wav_pos < wav_frames )	{
		if ( n > 1024 )
			n = 1024;
		for ( i = 0; i < n && wav_pos < wav_frames; i++ )	{
			p = wav_data + wav_pos * wav_frame_bytes;
			sum[i*2] = (wav_sample( p ) * wav_gain) >> 15;
			if ( wav_spec.channels > 1 )
				p += (wav_spec.format & 0xff) / 8;
			sum[i*2+1] = (wav_sample( p ) * wav_gain) >> 15;
			wav_frac += wav_step;
			wav_pos += wav_frac >> 16;
			wav_frac &= 0xffff;
			if ( wav_pos >= wav_frames && wav_loop )
				wav_pos %= wav_frames;
		}
		digi_mix_frames( stream, sum, i );
		stream += i * frame_bytes;
		len -= i * frame_bytes;
	}
}

static int wav_start( FILE *fp, int loop )
{
	int freq;
	Uint32 size;

	if ( !SDL_LoadWAV_RW( SDL_RWFromFP( fp, 1 ), 1, &wav_spec, &wav_data, &size ) )	{
		wav_data = NULL;
		return 0;
	}
	Mix_QuerySpec( &freq, NULL, NULL );
	wav_frame_bytes = wav_spec.channels * (wav_spec.format & 0xff) / 8;
	wav_frames = size / wav_frame_bytes;
	wav_step = (wav_spec.freq / freq << 16) + ((uint)(wav_spec.freq % freq) << 16) / freq;
	wav_pos = 0;
	wav_frac = 0;
	wav_loop = loop;
	Mix_HookMusic( wav_mix, NULL );
	return 1;
}

void midi_set_master_volume( int mvolume )
{
	// HMI scales the channel volumes; on a GM synth the level goes with their square
	Mix_VolumeMusic( mvolume * mvolume * MIX_MAX_VOLUME / (127*127) );
	wav_gain = mvolume * mvolume * 0x8000 / (127*127);
}

int digi_init_midi()
{
	if ( digi_midi_type > 0 )	{
		// timidity in SDL_mixer looks only for timidity.cfg
		setenv( "TIMIDITY_CFG", "/etc/timidity/freepats.cfg", 0 );
	}
	return 0;
}

void digi_stop_current_song()
{
	// Stop last song...
	if ( Song )	{
		Mix_HaltMusic();
		Mix_FreeMusic( Song );
		Song = NULL;
	}
	if ( wav_data )	{
		Mix_HookMusic( NULL, NULL );
		SDL_FreeWAV( wav_data );
		wav_data = NULL;
	}
}

void digi_close_midi()
{
	if (digi_midi_type>0)	{
		digi_stop_current_song();
	}
}

void digi_play_midi_song( char * filename, char * melodic_bank, char * drum_bank, int loop )
{
	char fname[128];
	ubyte *hmp, *mid;
	int hmp_size, mid_size, looped;
	CFILE *fp;
	FILE *wav;

	if ( !Mix_QuerySpec( NULL, NULL, NULL ) ) return;
	if ( digi_midi_type <= 0 )	return;

	digi_stop_current_song();

	if ( filename == NULL )	return;

	strcpy( digi_last_midi_song, filename );
	strcpy( digi_last_melodic_bank, melodic_bank );
	strcpy( digi_last_drum_bank, drum_bank );

	if ( midi_volume < 1 )
		return;				// Don't play song if volume == 0;

	// A recording with the same name replaces the song
	strcpy( fname, filename );
	if ( strrchr( fname, '.' ) )
		*strrchr( fname, '.' ) = 0;
	strcat( fname, ".wav" );
	wav = fopen( fname, "rb" );
	if ( wav )	{
		if ( !wav_start( wav, loop ) )
			mprintf( (1, "SDL: %s", SDL_GetError() ));
		return;
	}

	fp = cfopen( filename, "rb" );
	if (!fp) {
 		mprintf( (1, "Error opening midi file, '%s'", filename ));
 		return;
	}
	hmp_size = cfilelength( fp );
	hmp = malloc( hmp_size );
	if ( !hmp || cfread( hmp, hmp_size, 1, fp ) != 1 )	{
		mprintf( (1, "Error reading midi file, '%s'", filename ));
		free( hmp );
		cfclose( fp );
		return;
	}
	cfclose( fp );
	mid = hmp_to_mid( hmp, hmp_size, &mid_size, &looped );
	free( hmp );
	if ( !mid )	{
		mprintf( (1, "Not an HMP file, '%s'", filename ));
		return;
	}
	Song = Mix_LoadMUSType_RW( SDL_RWFromMem( mid, mid_size ), MUS_MID, 1 );
	free( mid );
	if ( !Song )	{
		mprintf( (1, "SDL_mixer: %s", Mix_GetError() ));
		return;
	}
	if ( Mix_PlayMusic( Song, (loop || looped) ? -1 : 0 ) < 0 )
		mprintf( (1, "SDL_mixer: %s", Mix_GetError() ));
}

void digi_set_midi_volume( int mvolume )
{
	int old_volume = midi_volume;

	if ( mvolume > 127 )
		midi_volume = 127;
	else if ( mvolume < 0 )
		midi_volume = 0;
	else
		midi_volume = mvolume;

	if ( (digi_midi_type > 0) && Mix_QuerySpec( NULL, NULL, NULL ) )		{
		if (  (old_volume < 1) && ( midi_volume > 1 ) )	{
			if ( Song == NULL && wav_data == NULL )
				digi_play_midi_song( digi_last_midi_song, digi_last_melodic_bank, digi_last_drum_bank, 1 );
		}
		midi_set_master_volume( midi_volume );
	}
}
