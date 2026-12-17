/* Sound effects stub: silent */

#include "types.h"
#include "fix.h"
#include "vecmat.h"
#include "digi.h"

int digi_driver_board = 0;
int digi_driver_port = 0;
int digi_driver_irq = 0;
int digi_driver_dma = 0;
int digi_timer_rate = 9943;		// rate for the timer to go off to handle the driver system (120 Hz)
int digi_lomem = 0;

int digi_init()
{
	return 0;
}

void digi_play_sample(int sndnum, fix max_volume)
{
	(void)sndnum; (void)max_volume;
}

void digi_play_sample_once(int sndnum, fix max_volume)
{
	(void)sndnum; (void)max_volume;
}

int digi_link_sound_to_object(int soundnum, short objnum, int forever, fix max_volume)
{
	(void)soundnum; (void)objnum; (void)forever; (void)max_volume;
	return -1;
}

int digi_link_sound_to_pos(int soundnum, short segnum, short sidenum, vms_vector *pos, int forever, fix max_volume)
{
	(void)soundnum; (void)segnum; (void)sidenum; (void)pos; (void)forever; (void)max_volume;
	return -1;
}

int digi_link_sound_to_object2(int soundnum, short objnum, int forever, fix max_volume, fix max_distance)
{
	(void)soundnum; (void)objnum; (void)forever; (void)max_volume; (void)max_distance;
	return -1;
}

void digi_play_sample_3d(int soundno, int angle, int volume, int no_dups)
{
	(void)soundno; (void)angle; (void)volume; (void)no_dups;
}

void digi_init_sounds()
{
}

void digi_sync_sounds()
{
}

void digi_kill_sound_linked_to_segment(int segnum, int sidenum, int soundnum)
{
	(void)segnum; (void)sidenum; (void)soundnum;
}

void digi_kill_sound_linked_to_object(int objnum)
{
	(void)objnum;
}

void digi_set_digi_volume(int dvolume)
{
	(void)dvolume;
}

void digi_set_volume(int dvolume, int mvolume)
{
	digi_set_midi_volume(mvolume);
	digi_set_digi_volume(dvolume);
}

void digi_pause_all()
{
}

void digi_resume_all()
{
}

void digi_stop_all()
{
}

int digi_set_max_channels(int n)
{
	(void)n;
	return 0;
}
