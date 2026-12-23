/* Timer: the PC timer chip as bios/timer.asm programs it, counted from the host clock */

#include <mint/osbind.h>
#include <mint/sysvars.h>

#include "sdlarch.h"
#include "types.h"
#include "fix.h"
#include "timer.h"

static struct {
	ubyte in_timer;
	int _timer_cnt;			/* timer chip reload value, 65536 is the BIOS 18.2 Hz */
	unsigned int tick_count;	/* interrupts handled since the count was loaded */
	unsigned long long start;	/* host clock in timer chip pulses when it was loaded */
	void (*joystick_poller)(int);
	ubyte Installed;
} TimerData = { 0, 65536 };

#define MFP_TCDR	((volatile unsigned char *)0xfffffa23L)
#define TIMER_C_COUNT	192		/* timer C counts down from here 200 times a second */

/* clock_gettime of mintlib jumps by up to 2 s on TOS */
static unsigned long long timer_host_pulses(void)
{
	static unsigned long long last;
	unsigned long long now;
	unsigned long ticks;
	unsigned char count;
	long ssp;

	/* not Supexec: FreeMiNT runs its function like a signal handler, which is slow */
	ssp = Super(0L);
	do {
		ticks = *_hz_200;
		count = *MFP_TCDR;
		(void)*MFP_TCDR;	/* time for a pending interrupt to be taken */
	} while (ticks != *_hz_200);
	SuperToUser(ssp);

	now = (unsigned long long)ticks * TIMER_C_COUNT;
	if (count < TIMER_C_COUNT)
		now += TIMER_C_COUNT - count;
	if (now < last)
		now = last;
	last = now;
	return now * TIMER_FREQUENCY / (200 * TIMER_C_COUNT);
}

static void timer_load_count(int count_val)
{
	TimerData._timer_cnt = count_val;
	TimerData.tick_count = 0;
	TimerData.start = timer_host_pulses();
}

// Runs the interrupts that fell due since the last call, one after the other.
static void timer_handler(unsigned long long stamp)
{
	unsigned int ticks = (unsigned int)(stamp / TimerData._timer_cnt);

	if (!TimerData.Installed || TimerData.in_timer)
		return;
	TimerData.in_timer = 1;
	while (TimerData.tick_count != ticks) {
		TimerData.tick_count++;
		if (TimerData.joystick_poller)
			TimerData.joystick_poller(TimerData._timer_cnt);
	}
	TimerData.in_timer = 0;
}

// Number of 1.19 MHz pulses since the count was loaded.
static unsigned long long timer_get_stamp64(void)
{
	unsigned long long stamp;

	if (!TimerData.start)
		timer_load_count(TimerData._timer_cnt);
	stamp = timer_host_pulses() - TimerData.start;
	timer_handler(stamp);
	return stamp;
}

static fix timer_stamp_to_fix(unsigned long long stamp)
{
	return (fix)((stamp << 16) / TIMER_FREQUENCY);
}

void timer_init()
{
	if (TimerData.Installed)
		return;
	timer_load_count(65536);
	TimerData.Installed = 1;
	atexit(timer_close);
}

void timer_close()
{
	TimerData.Installed = 0;
}

void timer_set_rate(int count_val)
{
	// 0 and anything above 65535 give 65536, the normal DOS rate
	if ((unsigned int)count_val > 65535 || count_val == 0)
		count_val = 65536;
	timer_load_count(count_val);
}

void timer_set_joyhandler(void (*joy_handler)(int))
{
	TimerData.joystick_poller = joy_handler;
}

// Runs the ticks that fell due, for loops that poll the joystick without reading the time.
void timer_run_due_ticks(void)
{
	timer_get_stamp64();
}

fix timer_get_fixed_seconds()
{
	return timer_stamp_to_fix(timer_get_stamp64());
}

fix timer_get_fixed_secondsX()
{
	return timer_stamp_to_fix(timer_get_stamp64());
}

fix timer_get_approx_seconds()
{
	unsigned long long stamp = timer_get_stamp64();

	return timer_stamp_to_fix(stamp - stamp % TimerData._timer_cnt);
}
