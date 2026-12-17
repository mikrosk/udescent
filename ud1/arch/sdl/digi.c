/* Sound effects: the logic of main/digi.c, played by a small mixer added to the SDL_mixer output */

#include <stdlib.h>
#include <stdio.h>
#include <string.h>

#include "fix.h"
#include "object.h"
#include "mono.h"
#include "digi.h"
#include "sounds.h"
#include "args.h"
#include "newdemo.h"
#include "game.h"
#include "error.h"
#include "wall.h"
#include "piggy.h"
#include "kconfig.h"

#include "sdlarch.h"
#pragma pack(push)
#pragma pack()
#include <SDL_mixer.h>
#pragma pack(pop)

#define DIGI_SAMPLES		1024		// frames mixed in one pass
#define DIGI_LEVELS		129		// volume steps of 256, 0 to 0x8000

#define _DIGI_MAX_VOLUME (16384)	//16384

#define _MAX_VOICES		32
#define _ERR_NO_SLOTS	0xffff

typedef ushort WORD;

static int	Digi_initialized 		= 0;
static int	digi_atexit_called	= 0;			// Set to 1 if atexit(digi_close) was called

int digi_driver_board				= 0;
int digi_driver_port					= 0;
int digi_driver_irq					= 0;
int digi_driver_dma					= 0;
static int digi_max_channels		= 8;
static int digi_driver_rate		= 11025;			// rate of the sounds
int digi_device_rate					= 11025;			// rate asked from SDL (DigiRate in descent.cfg)
int digi_timer_rate					= 9943;			// rate for the timer to go off to handle the driver system (120 Hz)
int digi_lomem 						= 0;
static int digi_volume				= _DIGI_MAX_VOLUME;		// Max volume

extern int midi_volume;
extern int digi_init_midi();
extern void digi_close_midi();
extern void digi_stop_current_song();
extern void midi_set_master_volume( int mvolume );
void digi_reset_digi_sounds();

#define SOF_USED				1 		// Set if this sample is used
#define SOF_PLAYING			2		// Set if this sample is playing on a channel
#define SOF_LINK_TO_OBJ		4		// Sound is linked to a moving object. If object dies, then finishes play and quits.
#define SOF_LINK_TO_POS		8		// Sound is linked to segment, pos
#define SOF_PLAY_FOREVER	16		// Play forever (or until level is stopped), otherwise plays once

#pragma pack(push)
#pragma pack()
typedef struct sound_object {
	short			signature;		// A unique signature to this sound
	ubyte			flags;			// Used to tell if this slot is used and/or currently playing, and how long.
	fix			max_volume;		// Max volume that this sound is playing at
	fix			max_distance;	// The max distance that this sound can be heard at...
	int			volume;			// Volume that this sound is playing at
	int			pan;				// Pan value that this sound is playing at
	WORD			handle;			// What handle this sound is playing on.  Valid only if SOF_PLAYING is set.
	short			soundnum;		// The sound number that is playing
	union {
		struct {
			short			segnum;				// Used if SOF_LINK_TO_POS field is used
			short			sidenum;
			vms_vector	position;
		};
		struct {
			short			objnum;				// Used if SOF_LINK_TO_OBJ field is used
			short			objsignature;
		};
	};
} sound_object;
#pragma pack(pop)

#define MAX_SOUND_OBJECTS 16
sound_object SoundObjects[MAX_SOUND_OBJECTS];
short next_signature=0;

int digi_sounds_initialized=0;

//------------------------------------------------------------------------
// Mixer: voices of 8 bit unsigned sounds at the device rate, added to the
// stream of SDL_mixer. A voice adds two volume table entries per frame.

typedef struct voice {
	ubyte		*data;			// NULL if the voice is free
	int		length;
	int		pos;
	int		loop;
	int		soundnum;
	int		volume, pan;	// as the game gives them: 0-0x7fff, 0-0xffff
	short		*left, *right;	// rows of voltab for each side
} voice;

static voice Voices[_MAX_VOICES];
static short voltab[DIGI_LEVELS][256];	// (sample - 128) * level * 2: level 128 is full scale
static Uint16 out_format;
static int out_freq;
static int out_channels;
static int out_frame_bytes;

// The sounds as voices play them: piggy's data at 11025 Hz, else copies at
// the device rate in device_sound_data
static digi_sound DeviceSounds[MAX_SOUND_FILES];
static ubyte *device_sound_data;
static int sounds_loaded;					// piggy has read the sounds

int digi_xlat_sound(int soundno);

static void voltab_init( void )
{
	int level, i;

	for ( level = 0; level < DIGI_LEVELS; level++ )
		for ( i = 0; i < 256; i++ )
			voltab[level][i] = (i - 128) * level * 2;
}

static void voice_set_gain( voice *v )
{
	int volume = v->volume, pan = v->pan, left, right;

	if ( volume > 0x7fff ) volume = 0x7fff;
	if ( volume < 0 ) volume = 0;
	if ( pan > 0xffff ) pan = 0xffff;
	if ( pan < 0 ) pan = 0;
	// As measured on the DOS game: a side keeps full volume until the pan passes the middle
	left = (volume * (pan < 0x8000 ? 0x8000 : 0x10000 - pan)) >> 15;
	right = (volume * (pan > 0x8000 ? 0x8000 : pan)) >> 15;
	v->left = voltab[(left + 128) >> 8];
	v->right = voltab[(right + 128) >> 8];
}

static WORD voice_start( int soundnum, int volume, int pan, int loop )
{
	int i;
	voice *v;

	if ( DeviceSounds[soundnum].length < 1 )
		return _ERR_NO_SLOTS;

	for (i=0; i<_MAX_VOICES; i++ )
		if ( !Voices[i].data )
			break;
	if ( i == _MAX_VOICES )
		return _ERR_NO_SLOTS;

	// Registered after piggy's atexit handler, so the sound data outlives the mixer
	if (!digi_atexit_called)	{
		atexit( digi_close );
		digi_atexit_called = 1;
	}

	v = &Voices[i];
	SDL_LockAudio();
	v->length = DeviceSounds[soundnum].length;
	v->pos = 0;
	v->loop = loop;
	v->soundnum = soundnum;
	v->volume = volume;
	v->pan = pan;
	voice_set_gain( v );
	v->data = DeviceSounds[soundnum].data;
	SDL_UnlockAudio();
	return i;
}

static int voice_done( WORD handle )
{
	return handle >= _MAX_VOICES || !Voices[handle].data;
}

static void voice_stop( WORD handle )
{
	if ( handle >= _MAX_VOICES ) return;
	SDL_LockAudio();
	Voices[handle].data = NULL;
	SDL_UnlockAudio();
}

static WORD voice_find( int soundnum )
{
	int i;

	for (i=0; i<_MAX_VOICES; i++ )
		if ( Voices[i].data && Voices[i].soundnum == soundnum )
			return i;
	return _ERR_NO_SLOTS;
}

static void voice_set_volume( WORD handle, int volume )
{
	if ( handle >= _MAX_VOICES ) return;
	SDL_LockAudio();
	Voices[handle].volume = volume;
	voice_set_gain( &Voices[handle] );
	SDL_UnlockAudio();
}

static void voice_set_pan( WORD handle, int pan )
{
	if ( handle >= _MAX_VOICES ) return;
	SDL_LockAudio();
	Voices[handle].pan = pan;
	voice_set_gain( &Voices[handle] );
	SDL_UnlockAudio();
}

// Adds n frames of the voice to sum
static void voice_mix( voice *v, int *sum, int n )
{
	ubyte *d;
	int pos = v->pos, length = v->length, c;
	short *left = v->left, *right = v->right;

	while ( n > 0 )	{
		c = length - pos;
		if ( c > n )
			c = n;
		n -= c;
		d = v->data + pos;
		pos += c;
		while ( c-- > 0 )	{
			unsigned s = *d++;
			sum[0] += left[s];
			sum[1] += right[s];
			sum += 2;
		}
		if ( pos >= length )	{
			if ( !v->loop )	{
				v->data = NULL;
				return;
			}
			pos = 0;
		}
	}
	v->pos = pos;
}

// Adds count samples of 16 bit scale to the stream in the device format,
// clipping once
static void out_samples( Uint8 *stream, const int *sum, int count )
{
	int i, s, hi, flip;

	if ( out_format == AUDIO_S16SYS )	{
		Sint16 *p = (Sint16 *)stream;

		for ( i = 0; i < count; i++ )	{
			s = sum[i] + p[i];
			p[i] = s < -32768 ? -32768 : s > 32767 ? 32767 : s;
		}
	} else if ( out_format == AUDIO_S8 )	{
		Sint8 *p = (Sint8 *)stream;

		for ( i = 0; i < count; i++ )	{
			s = sum[i] + p[i] * 256 + 32768;
			p[i] = (s < 0 ? 0 : s > 65535 ? 255 : s >> 8) - 128;
		}
	} else if ( out_format == AUDIO_U8 )	{
		for ( i = 0; i < count; i++ )	{
			s = sum[i] + stream[i] * 256;
			stream[i] = s < 0 ? 0 : s > 65535 ? 255 : s >> 8;
		}
	} else	{
		// the other 16 bit formats, a byte at a time
		hi = out_format & 0x1000 ? 0 : 1;		// AUDIO_*MSB
		flip = out_format & 0x8000 ? 0x8000 : 0;	// signed to and from offset binary
		for ( i = 0; i < count; i++, stream += 2 )	{
			s = sum[i] + (((stream[hi] << 8) | stream[hi ^ 1]) ^ flip);
			s = s < 0 ? 0 : s > 65535 ? 65535 : s;
			s ^= flip;
			stream[hi] = s >> 8;
			stream[hi ^ 1] = s;
		}
	}
}

// Adds n frames of 16 bit stereo to the stream, in the format SDL gave
void digi_mix_frames( Uint8 *stream, int *sum, int n )
{
	out_samples( stream, sum, n * 2 );
}

static void digi_mix( void *udata, Uint8 *stream, int len )
{
	static int sum[DIGI_SAMPLES*2];
	int n, active;
	voice *v;

	udata = udata;

	while ( (n = len / out_frame_bytes) > 0 )	{
		if ( n > DIGI_SAMPLES )
			n = DIGI_SAMPLES;
		active = 0;
		for ( v = Voices; v < Voices + _MAX_VOICES; v++ )	{
			if ( !v->data ) continue;
			if ( !active )	{
				memset( sum, 0, n * 2 * sizeof(int) );
				active = 1;
			}
			voice_mix( v, sum, n );
		}
		if ( active )
			out_samples( stream, sum, n * 2 );
		stream += n * out_frame_bytes;
		len -= n * out_frame_bytes;
	}
}

// Length of a sound of digi_driver_rate at the device rate
static int sound_length( int length )
{
	unsigned rate = out_freq;

	return length / digi_driver_rate * rate + ((length % digi_driver_rate) * rate + digi_driver_rate / 2) / digi_driver_rate;
}

// Linear interpolation to n samples at the device rate. Both rates are
// divided by their common divisor: acc counts in 1/period of a source
// sample and weight[acc] is the share of the next sample, 0-255. Past the
// last sample it goes towards the first one, so a looping sound joins
// without a step.
static void sound_resample( ubyte *src, int length, ubyte *dst, int n, ubyte *weight, unsigned step, unsigned period )
{
	ubyte *s = src, *last = src + length - 1;
	unsigned acc = 0;
	short a, d;

	while ( n-- > 0 )	{
		a = *s;
		d = (s < last ? s[1] : *src) - a;
		*dst++ = (a * 256 + d * weight[acc] + 128) >> 8;
		for ( acc += step; acc >= period; acc -= period )
			s++;
	}
}

// Makes DeviceSounds of the sounds the game can play: with -lowmem piggy has
// read only those
static void digi_convert_sounds()
{
	static ubyte needed[MAX_SOUND_FILES];
	int i, s, size;
	unsigned step, period, g, r;
	ubyte *p, *weight;

	free( device_sound_data );
	device_sound_data = NULL;
	memset( DeviceSounds, 0, sizeof(DeviceSounds) );
	memset( needed, 0, sizeof(needed) );
	for ( i = 0; i < MAX_SOUNDS; i++ )	{
		s = digi_xlat_sound( i );
		if ( s >= 0 && s < MAX_SOUND_FILES && GameSounds[s].data && GameSounds[s].length > 0 )
			needed[s] = 1;
	}

	if ( out_freq == digi_driver_rate )	{
		for ( i = 0; i < MAX_SOUND_FILES; i++ )
			if ( needed[i] )
				DeviceSounds[i] = GameSounds[i];
		return;
	}

	size = 0;
	for ( i = 0; i < MAX_SOUND_FILES; i++ )
		if ( needed[i] )
			size += sound_length( GameSounds[i].length );
	for ( g = digi_driver_rate, r = out_freq; r; )	{
		s = g % r;
		g = r;
		r = s;
	}
	step = digi_driver_rate / g;
	period = out_freq / g;
	weight = malloc( period );
	if ( size )
		device_sound_data = malloc( size );
	if ( !weight || !device_sound_data )	{
		if ( size )
			printf( "SOUND: no memory for the sounds at %d Hz\n", out_freq );
		free( weight );
		free( device_sound_data );
		device_sound_data = NULL;
		return;
	}
	for ( r = 0; r < period; r++ )
		weight[r] = r * 256 / period;
	p = device_sound_data;
	for ( i = 0; i < MAX_SOUND_FILES; i++ )
		if ( needed[i] )	{
			DeviceSounds[i].data = p;
			DeviceSounds[i].length = sound_length( GameSounds[i].length );
			sound_resample( GameSounds[i].data, GameSounds[i].length, p, DeviceSounds[i].length, weight, step, period );
			p += DeviceSounds[i].length;
		}
	free( weight );
}

// Called once piggy has read the sounds
void digi_load_sounds()
{
	sounds_loaded = 1;
	if ( Digi_initialized && digi_driver_board > 0 )
		digi_convert_sounds();
}
//------------------------------------------------------------------------

int digi_xlat_sound(int soundno)
{
	if ( soundno < 0 || soundno >= MAX_SOUNDS ) return -1;

	if ( digi_lomem )	{
		soundno = AltSounds[soundno];
		if ( soundno == 255 ) return -1;
	}
	if ( Sounds[soundno] == 255 ) return -1;
	return Sounds[soundno];
}


void digi_close_digi()
{
	if (digi_driver_board>0)	{
		Mix_SetPostMix( NULL, NULL );
		Mix_CloseAudio();
		memset( Voices, 0, sizeof(Voices) );
		memset( DeviceSounds, 0, sizeof(DeviceSounds) );
		free( device_sound_data );
		device_sound_data = NULL;
	}
}


void digi_close()
{
	if (!Digi_initialized) return;
	Digi_initialized = 0;

	digi_close_midi();
	digi_close_digi();
}

int digi_init_digi()
{
	int bits, samples;

	if ( digi_driver_board > 0 )	{
		// The device may give any rate and format, but stereo only. The buffer
		// lasts 23 ms: 256 frames at 11025 Hz.
		for ( samples = 1; samples * 2 * digi_driver_rate <= digi_device_rate * 256; samples *= 2 )
			;
		if ( Mix_OpenAudio( digi_device_rate, AUDIO_S16SYS, 2, samples ) < 0 )	{
			printf( "SOUND: (SDL) '%s'\n", Mix_GetError() );
			return 1;
		}
		Mix_QuerySpec( &out_freq, &out_format, &out_channels );
		bits = out_format & 0xff;
		out_frame_bytes = out_channels * bits / 8;
		if ( out_channels != 2 || (bits != 8 && bits != 16) || out_freq < 1 )	{
			if ( out_channels != 2 )
				printf( "SOUND: (SDL) not stereo, the mixer needs 2 channels\n" );
			else
				printf( "SOUND: (SDL) no mixer for format 0x%x, %d Hz\n", out_format, out_freq );
			Mix_CloseAudio();
			return 1;
		}
		voltab_init();
		if ( sounds_loaded )
			digi_convert_sounds();
		Mix_SetPostMix( digi_mix, NULL );
	}
	return 0;
}

int digi_init()
{
	// Both devices are SDL; descent.cfg names DOS sound cards
	digi_driver_board = 1;
	digi_midi_type = 1;

	if ( FindArg( "-nomusic" ))
		digi_midi_type = 0;

	if (digi_init_midi() || digi_init_digi())	{
		// No sound device: the game runs silently
		digi_driver_board = 0;
		digi_midi_type = 0;
		return 0;
	}
	Digi_initialized = 1;

	digi_init_sounds();
	digi_set_midi_volume( midi_volume );

	digi_reset_digi_sounds();

	return 0;
}

// Toggles sound system on/off
void digi_reset()
{
	if ( Digi_initialized )	{
		digi_reset_digi_sounds();
		digi_close();
		mprintf( (0, "Sound system DISABLED.\n" ));
	} else {
		digi_init();
		mprintf( (0, "Sound system ENABLED.\n" ));
	}
}

static int next_handle = 0;
static WORD SampleHandles[32] = { 0xffff, 0xffff, 0xffff,0xffff,0xffff,0xffff,0xffff,0xffff,0xffff,0xffff,0xffff,0xffff,0xffff,0xffff,0xffff,0xffff,0xffff,0xffff,0xffff,0xffff,0xffff,0xffff,0xffff,0xffff,0xffff,0xffff,0xffff,0xffff,0xffff,0xffff,0xffff,0xffff };
static int SoundNums[32] = { -1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1 };
static uint SoundVolumes[32] = { -1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1,-1 };

void digi_reset_digi_sounds()
{
	int i;

	if ( !Digi_initialized ) return;
	if ( digi_driver_board <= 0 )	return;

	for (i=0; i<32; i++ )	{
		if (SampleHandles[i] < _MAX_VOICES )	{
			if ( !voice_done( SampleHandles[i])  )		{
				//mprintf(( 0, "Stopping sound %d.\n", next_handle ));
				voice_stop( SampleHandles[i] );
			}
			SampleHandles[i] = 0xffff;
		}
		SoundNums[i] = -1;
	}
}

void reset_sounds_on_channel( int channel )
{
	int i;

	if ( !Digi_initialized ) return;
	if ( digi_driver_board <= 0 )	return;

	for (i=0; i<digi_max_channels; i++ )	{
		if (SampleHandles[i] == channel )	{
			SampleHandles[i] = 0xffff;
			SoundNums[i] = -1;
		}
	}
}


int digi_set_max_channels(int n)
{
	digi_max_channels	= n;

	if ( digi_max_channels < 1 )
		digi_max_channels = 1;
	if ( digi_max_channels > (32-MAX_SOUND_OBJECTS) )
		digi_max_channels = (32-MAX_SOUND_OBJECTS);

	if ( !Digi_initialized ) return 0;
	if ( digi_driver_board <= 0 )	return 0;

	digi_reset_digi_sounds();
	return 0;
}

WORD digi_start_sound( short soundnum, int volume, int pan )
{
	int i, ntries;
	WORD sHandle;

	if ( !Digi_initialized ) return 0xFFFF;
	if ( digi_driver_board <= 0 )	return 0xFFFF;

	ntries = 0;

TryNextChannel:
	if ( (SampleHandles[next_handle] < _MAX_VOICES) && (!voice_done( SampleHandles[next_handle]))  )		{
		if ( (SoundVolumes[next_handle] > digi_volume) && (ntries<digi_max_channels) )	{
			//mprintf(( 0, "Not stopping loud sound %d.\n", next_handle ));
			next_handle++;
			if ( next_handle >= digi_max_channels )
				next_handle = 0;
			ntries++;
			goto TryNextChannel;
		}
		//mprintf(( 0, "[SS:%d]", next_handle ));
		voice_stop( SampleHandles[next_handle] );
		SampleHandles[next_handle] = 0xffff;
	}

	SoundNums[next_handle] = -1;

	sHandle = voice_start( soundnum, volume, pan, 0 );
	if ( sHandle == _ERR_NO_SLOTS )	{
		mprintf(( 1, "NOT ENOUGH SOUND SLOTS!!!\n" ));
		return sHandle;
	}
	//mprintf(( 0, "Starting sound on channel %d\n", sHandle ));

#ifndef NDEBUG
	verify_sound_channel_free( sHandle );
	Assert( sHandle != _ERR_NO_SLOTS );
#endif

	for (i=0; i<digi_max_channels; i++ )	{
		if (SampleHandles[i] == sHandle )	{
			SampleHandles[i] = 0xffff;
			SoundNums[i] = -1;
		}
	}
	SampleHandles[next_handle] = sHandle;
	SoundNums[next_handle] = soundnum;
	SoundVolumes[next_handle]  = volume;
//	mprintf(( 0, "Starting sample %d at volume %d\n", next_handle, volume  ));
//	if (SoundVolumes[next_handle] > digi_volume)
//		mprintf(( 0, "Starting loud sample %d\n", next_handle ));
	next_handle++;
	if ( next_handle >= digi_max_channels )
		next_handle = 0;
	return sHandle;
}

void digi_play_sample_once( int soundno, fix max_volume )
{
	WORD SampleHandle;
	digi_sound *snd;

#ifdef NEWDEMO
	if ( Newdemo_state == ND_STATE_RECORDING )
		newdemo_record_sound( soundno );
#endif
	soundno = digi_xlat_sound(soundno);

	if (!Digi_initialized) return;
	if (digi_driver_board<1) return;
	if (soundno < 0 ) return;
	snd = &GameSounds[soundno];
	if (snd==NULL) {
		Int3();
		return;
	}

	SampleHandle = voice_find( soundno );
	if ( (SampleHandle < _MAX_VOICES) && (!voice_done( SampleHandle)) )	{
		voice_stop( SampleHandle );
	}

   // start the sample playing
	digi_start_sound( soundno, fixmuldiv(max_volume,digi_volume,F1_0), 0xffff/2 );
}


void digi_play_sample( int soundno, fix max_volume )
{
	digi_sound *snd;

#ifdef NEWDEMO
	if ( Newdemo_state == ND_STATE_RECORDING )
		newdemo_record_sound( soundno );
#endif
	soundno = digi_xlat_sound(soundno);

	if (!Digi_initialized) return;
	if (digi_driver_board<1) return;
	if (soundno < 0 ) return;
	snd = &GameSounds[soundno];
	if (snd==NULL) {
		Int3();
		return;
	}

	//mprintf( (0, "Playing sample of length %d\n", snd->length ));

   // start the sample playing
	digi_start_sound( soundno, fixmuldiv(max_volume,digi_volume,F1_0), 0xffff/2 );
}


void digi_play_sample_3d( int soundno, int angle, int volume, int no_dups )
{
	digi_sound *snd;

	no_dups = 1;

#ifdef NEWDEMO
	if ( Newdemo_state == ND_STATE_RECORDING )		{
		if ( no_dups )
			newdemo_record_sound_3d_once( soundno, angle, volume );
		else
			newdemo_record_sound_3d( soundno, angle, volume );
	}
#endif
	soundno = digi_xlat_sound(soundno);

	if (!Digi_initialized) return;
	if (digi_driver_board<1) return;
	if (soundno < 0 ) return;
	snd = &GameSounds[soundno];
	if (snd==NULL) {
		Int3();
		return;
	}

	if (volume < 10 ) return;

   // start the sample playing
	digi_start_sound( soundno, fixmuldiv(volume,digi_volume,F1_0), angle );
}

void digi_set_digi_volume( int dvolume )
{
	dvolume = fixmuldiv( dvolume, _DIGI_MAX_VOLUME, 0x7fff);
	if ( dvolume > _DIGI_MAX_VOLUME )
		digi_volume = _DIGI_MAX_VOLUME;
	else if ( dvolume < 0 )
		digi_volume = 0;
	else
		digi_volume = dvolume;

	if ( !Digi_initialized ) return;
	if ( digi_driver_board <= 0 )	return;

	digi_sync_sounds();
}


// 0-0x7FFF
void digi_set_volume( int dvolume, int mvolume )
{
	digi_set_midi_volume( mvolume );
	digi_set_digi_volume( dvolume );
//	mprintf(( 1, "Volume: 0x%x and 0x%x\n", digi_volume, midi_volume ));
}

void digi_get_sound_loc( vms_matrix * listener, vms_vector * listener_pos, int listener_seg, vms_vector * sound_pos, int sound_seg, fix max_volume, int *volume, int *pan, fix max_distance )
{
	vms_vector	vector_to_sound;
	fix angle_from_ear, cosang,sinang;
	fix distance;
	fix path_distance;

	*volume = 0;
	*pan = 0;

	max_distance = (max_distance*5)/4;		// Make all sounds travel 1.25 times as far.

	//	Warning: Made the vm_vec_normalized_dir be vm_vec_normalized_dir_quick and got illegal values to acos in the fang computation.
	distance = vm_vec_normalized_dir_quick( &vector_to_sound, sound_pos, listener_pos );

	if (distance < max_distance )	{
		int num_search_segs = f2i(max_distance/20);
		if ( num_search_segs < 1 ) num_search_segs = 1;

		path_distance = find_connected_distance(listener_pos, listener_seg, sound_pos, sound_seg, num_search_segs, WID_RENDPAST_FLAG );
		if ( path_distance > -1 )	{
			*volume = max_volume - fixdiv(path_distance,max_distance);
			//mprintf( (0, "Sound path distance %.2f, volume is %d / %d\n", f2fl(distance), *volume, max_volume ));
			if (*volume > 0 )	{
				angle_from_ear = vm_vec_delta_ang_norm(&listener->rvec,&vector_to_sound,&listener->uvec);
				fix_sincos(angle_from_ear,&sinang,&cosang);
				//mprintf( (0, "volume is %.2f\n", f2fl(*volume) ));
				if (Config_channels_reversed) cosang *= -1;
				*pan = (cosang + F1_0)/2;
			} else {
				*volume = 0;
			}
		}
	}
}


void digi_init_sounds()
{
	int i;

	if (!Digi_initialized) return;
	if (digi_driver_board<1) return;

	digi_reset_digi_sounds();

	for (i=0; i<MAX_SOUND_OBJECTS; i++ )	{
		if (digi_sounds_initialized) {
			if ( SoundObjects[i].flags & SOF_PLAYING )	{
				voice_stop( SoundObjects[i].handle );
			}
		}
		SoundObjects[i].flags = 0;	// Mark as dead, so some other sound can use this sound
	}
	digi_sounds_initialized = 1;
}

void digi_start_sound_object(int i)
{
	if (!Digi_initialized) return;
	if (digi_driver_board<1) return;

	// Sound is not playing, so we must start it again
	SoundObjects[i].signature=next_signature++;
	SoundObjects[i].handle = voice_start( SoundObjects[i].soundnum, fixmuldiv(SoundObjects[i].volume,digi_volume,F1_0),
	                                      SoundObjects[i].pan, SoundObjects[i].flags & SOF_PLAY_FOREVER );
	if (SoundObjects[i].handle != _ERR_NO_SLOTS )		{
		SoundObjects[i].flags |= SOF_PLAYING;
		//mprintf(( 0, "Starting sound object %d on channel %d\n", i, SoundObjects[i].handle ));
		reset_sounds_on_channel( SoundObjects[i].handle );
	}
//	else
//		mprintf( (1, "[Out of channels: %i] ", i ));

}

int digi_link_sound_to_object2( int org_soundnum, short objnum, int forever, fix max_volume, fix  max_distance )
{
	int i,volume,pan;
	object * objp;
	int soundnum;

	soundnum = digi_xlat_sound(org_soundnum);

	if ( max_volume < 0 ) return -1;
//	if ( max_volume > F1_0 ) max_volume = F1_0;

	if (!Digi_initialized) return -1;
	if (soundnum < 0 ) return -1;
	if (GameSounds[soundnum].data==NULL) {
		Int3();
		return -1;
	}
	if ((objnum<0)||(objnum>Highest_object_index))
		return -1;
	if (digi_driver_board<1) return -1;

	if ( !forever )	{
		// Hack to keep sounds from building up...
		digi_get_sound_loc( &Viewer->orient, &Viewer->pos, Viewer->segnum, &Objects[objnum].pos, Objects[objnum].segnum, max_volume,&volume, &pan, max_distance );
		digi_play_sample_3d( org_soundnum, pan, volume, 0 );
		return -1;
	}

	for (i=0; i<MAX_SOUND_OBJECTS; i++ )
		if (SoundObjects[i].flags==0)
			break;

	if (i==MAX_SOUND_OBJECTS) {
		mprintf((1, "Too many sound objects!\n" ));
		return -1;
	}

	SoundObjects[i].signature=next_signature++;
	SoundObjects[i].flags = SOF_USED | SOF_LINK_TO_OBJ;
	if ( forever )
		SoundObjects[i].flags |= SOF_PLAY_FOREVER;
	SoundObjects[i].objnum = objnum;
	SoundObjects[i].objsignature = Objects[objnum].signature;
	SoundObjects[i].max_volume = max_volume;
	SoundObjects[i].max_distance = max_distance;
	SoundObjects[i].volume = 0;
	SoundObjects[i].pan = 0;
	SoundObjects[i].soundnum = soundnum;

	objp = &Objects[SoundObjects[i].objnum];
	digi_get_sound_loc( &Viewer->orient, &Viewer->pos, Viewer->segnum,
                       &objp->pos, objp->segnum, SoundObjects[i].max_volume,
                       &SoundObjects[i].volume, &SoundObjects[i].pan, SoundObjects[i].max_distance );

	digi_start_sound_object(i);

	return SoundObjects[i].signature;
}

int digi_link_sound_to_object( int soundnum, short objnum, int forever, fix max_volume )
{																									// 10 segs away
	return digi_link_sound_to_object2( soundnum, objnum, forever, max_volume, 256*F1_0  );
}

int digi_link_sound_to_pos2( int org_soundnum, short segnum, short sidenum, vms_vector * pos, int forever, fix max_volume, fix max_distance )
{
	int i, volume, pan;
	int soundnum;

	soundnum = digi_xlat_sound(org_soundnum);

	if ( max_volume < 0 ) return -1;
//	if ( max_volume > F1_0 ) max_volume = F1_0;

	if (!Digi_initialized) return -1;
	if (soundnum < 0 ) return -1;
	if (GameSounds[soundnum].data==NULL) {
		Int3();
		return -1;
	}
	if (digi_driver_board<1) return -1;

	if ((segnum<0)||(segnum>Highest_segment_index))
		return -1;

	if ( !forever )	{
		// Hack to keep sounds from building up...
		digi_get_sound_loc( &Viewer->orient, &Viewer->pos, Viewer->segnum, pos, segnum, max_volume, &volume, &pan, max_distance );
		digi_play_sample_3d( org_soundnum, pan, volume, 0 );
		return -1;
	}

	for (i=0; i<MAX_SOUND_OBJECTS; i++ )
		if (SoundObjects[i].flags==0)
			break;

	if (i==MAX_SOUND_OBJECTS) {
		mprintf((1, "Too many sound objects!\n" ));
		return -1;
	}


	SoundObjects[i].signature=next_signature++;
	SoundObjects[i].flags = SOF_USED | SOF_LINK_TO_POS;
	if ( forever )
		SoundObjects[i].flags |= SOF_PLAY_FOREVER;
	SoundObjects[i].segnum = segnum;
	SoundObjects[i].sidenum = sidenum;
	SoundObjects[i].position = *pos;
	SoundObjects[i].soundnum = soundnum;
	SoundObjects[i].max_volume = max_volume;
	SoundObjects[i].max_distance = max_distance;
	SoundObjects[i].volume = 0;
	SoundObjects[i].pan = 0;
	digi_get_sound_loc( &Viewer->orient, &Viewer->pos, Viewer->segnum,
                       &SoundObjects[i].position, SoundObjects[i].segnum, SoundObjects[i].max_volume,
                       &SoundObjects[i].volume, &SoundObjects[i].pan, SoundObjects[i].max_distance );

	digi_start_sound_object(i);

	return SoundObjects[i].signature;
}

int digi_link_sound_to_pos( int soundnum, short segnum, short sidenum, vms_vector * pos, int forever, fix max_volume )
{
	return digi_link_sound_to_pos2( soundnum, segnum, sidenum, pos, forever, max_volume, F1_0 * 256 );
}


void digi_kill_sound_linked_to_segment( int segnum, int sidenum, int soundnum )
{
	int i,killed;

	soundnum = digi_xlat_sound(soundnum);

	if (!Digi_initialized) return;
	if (digi_driver_board<1) return;

	killed = 0;

	for (i=0; i<MAX_SOUND_OBJECTS; i++ )	{
		if ( (SoundObjects[i].flags & SOF_USED) && (SoundObjects[i].flags & SOF_LINK_TO_POS) )	{
			if ((SoundObjects[i].segnum == segnum) && (SoundObjects[i].soundnum==soundnum ) && (SoundObjects[i].sidenum==sidenum) )	{
				if ( SoundObjects[i].flags & SOF_PLAYING )	{
					voice_stop( SoundObjects[i].handle );
				}
				SoundObjects[i].flags = 0;	// Mark as dead, so some other sound can use this sound
				killed++;
			}
		}
	}
	// If this assert happens, it means that there were 2 sounds
	// that got deleted. Weird, get John.
	if ( killed > 1 )	{
		mprintf( (1, "ERROR: More than 1 sounds were deleted from seg %d\n", segnum ));
	}
}

void digi_kill_sound_linked_to_object( int objnum )
{
	int i,killed;

	if (!Digi_initialized) return;
	if (digi_driver_board<1) return;

	killed = 0;

	for (i=0; i<MAX_SOUND_OBJECTS; i++ )	{
		if ( (SoundObjects[i].flags & SOF_USED) && (SoundObjects[i].flags & SOF_LINK_TO_OBJ ) )	{
			if (SoundObjects[i].objnum == objnum)	{
				if ( SoundObjects[i].flags & SOF_PLAYING )	{
					voice_stop( SoundObjects[i].handle );
				}
				SoundObjects[i].flags = 0;	// Mark as dead, so some other sound can use this sound
				killed++;
			}
		}
	}
	// If this assert happens, it means that there were 2 sounds
	// that got deleted. Weird, get John.
	if ( killed > 1 )	{
		mprintf( (1, "ERROR: More than 1 sounds were deleted from object %d\n", objnum ));
	}
}


void digi_sync_sounds()
{
	int i;
	int oldvolume, oldpan;

	if (!Digi_initialized) return;
	if (digi_driver_board<1) return;

	for (i=0; i<MAX_SOUND_OBJECTS; i++ )	{
		if ( SoundObjects[i].flags & SOF_USED )	{
			oldvolume = SoundObjects[i].volume;
			oldpan = SoundObjects[i].pan;

			if ( !(SoundObjects[i].flags & SOF_PLAY_FOREVER) )	{
			 	// Check if its done.
				if (SoundObjects[i].flags & SOF_PLAYING) {
					if (voice_done(SoundObjects[i].handle) )	{
						SoundObjects[i].flags = 0;	// Mark as dead, so some other sound can use this sound
						continue;		// Go on to next sound...
					}
				}
			}

			if ( SoundObjects[i].flags & SOF_LINK_TO_POS )	{
				digi_get_sound_loc( &Viewer->orient, &Viewer->pos, Viewer->segnum,
                                &SoundObjects[i].position, SoundObjects[i].segnum, SoundObjects[i].max_volume,
                                &SoundObjects[i].volume, &SoundObjects[i].pan, SoundObjects[i].max_distance );

			} else if ( SoundObjects[i].flags & SOF_LINK_TO_OBJ )	{
				object * objp;

				objp = &Objects[SoundObjects[i].objnum];

				if ((objp->type==OBJ_NONE) || (objp->signature!=SoundObjects[i].objsignature))	{
					// The object that this is linked to is dead, so just end this sound if it is looping.
					if ( (SoundObjects[i].flags & SOF_PLAYING)  && (SoundObjects[i].flags & SOF_PLAY_FOREVER))	{
						voice_stop( SoundObjects[i].handle );
					}
					SoundObjects[i].flags = 0;	// Mark as dead, so some other sound can use this sound
					continue;		// Go on to next sound...
				} else {
					digi_get_sound_loc( &Viewer->orient, &Viewer->pos, Viewer->segnum,
	                                &objp->pos, objp->segnum, SoundObjects[i].max_volume,
                                   &SoundObjects[i].volume, &SoundObjects[i].pan, SoundObjects[i].max_distance );
				}
			}

			if (oldvolume != SoundObjects[i].volume) 	{
				if ( SoundObjects[i].volume < 1 )	{
					// Sound is too far away, so stop it from playing.
					if ((SoundObjects[i].flags & SOF_PLAYING)&&(SoundObjects[i].flags & SOF_PLAY_FOREVER))	{
						voice_stop( SoundObjects[i].handle );
						SoundObjects[i].flags &= ~SOF_PLAYING;		// Mark sound as not playing
					}
				} else {
					if (!(SoundObjects[i].flags & SOF_PLAYING))	{
						digi_start_sound_object(i);
					} else {
						voice_set_volume( SoundObjects[i].handle, fixmuldiv(SoundObjects[i].volume,digi_volume,F1_0) );
					}
				}
			}

			if (oldpan != SoundObjects[i].pan) 	{
				if (SoundObjects[i].flags & SOF_PLAYING)
					voice_set_pan( SoundObjects[i].handle, SoundObjects[i].pan );
			}


		}
	}

}


int sound_paused = 0;

void digi_pause_all()
{
	int i;

	if (!Digi_initialized) return;

	if (sound_paused==0)	{
		if ( digi_midi_type > 0 )	{
			midi_set_master_volume(0);
		}
		if (digi_driver_board>0)	{
			for (i=0; i<MAX_SOUND_OBJECTS; i++ )	{
				if ( (SoundObjects[i].flags & SOF_USED) && (SoundObjects[i].flags & SOF_PLAYING)&& (SoundObjects[i].flags & SOF_PLAY_FOREVER) )	{
					voice_stop( SoundObjects[i].handle );
					SoundObjects[i].flags &= ~SOF_PLAYING;		// Mark sound as not playing
				}
			}
		}
	}
	sound_paused++;
}

void digi_resume_all()
{
	if (!Digi_initialized) return;

	Assert( sound_paused > 0 );

	if (sound_paused==1)	{
		// resume sound here
		if ( digi_midi_type > 0 )	{
			midi_set_master_volume(midi_volume);
		}
	}
	sound_paused--;
}


void digi_stop_all()
{
	int i;

	if (!Digi_initialized) return;

	if ( digi_midi_type > 0 )	{
		digi_stop_current_song();
	}

	if (digi_driver_board>0)	{
		for (i=0; i<MAX_SOUND_OBJECTS; i++ )	{
			if ( SoundObjects[i].flags & SOF_USED )	{
				if ( SoundObjects[i].flags & SOF_PLAYING )	{
					voice_stop( SoundObjects[i].handle );
				}
				SoundObjects[i].flags = 0;	// Mark as dead, so some other sound can use this sound
			}
		}
	}
}

#ifndef NDEBUG
int verify_sound_channel_free( int channel )
{
	int i;
	if (digi_driver_board>0)	{
		for (i=0; i<MAX_SOUND_OBJECTS; i++ )	{
			if ( SoundObjects[i].flags & SOF_USED )	{
				if ( SoundObjects[i].flags & SOF_PLAYING )	{
					if ( SoundObjects[i].handle == channel )	{
						mprintf(( 0, "ERROR STARTING SOUND CHANNEL ON USED SLOT!!\n" ));
						Int3();	// Get John!
					}
				}
			}
		}
	}
	return 0;
}
#endif
