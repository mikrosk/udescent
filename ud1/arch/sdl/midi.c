/* Music stub: silent */

#include "types.h"
#include "fix.h"
#include "vecmat.h"
#include "digi.h"

int digi_midi_type = 0;
int digi_midi_port = 0;

void digi_play_midi_song(char *filename, char *melodic_bank, char *drum_bank, int loop)
{
	(void)filename; (void)melodic_bank; (void)drum_bank; (void)loop;
}

void digi_set_midi_volume(int mvolume)
{
	(void)mvolume;
}
