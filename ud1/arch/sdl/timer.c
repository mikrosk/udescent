/* Timer stub: host time since start-up */

#include <time.h>

#include "types.h"
#include "fix.h"
#include "timer.h"

static struct timespec timer_start;

void timer_init()
{
	clock_gettime(CLOCK_MONOTONIC, &timer_start);
}

void timer_set_rate(int count_val)
{
	(void)count_val;
}

fix timer_get_fixed_seconds()
{
	struct timespec now;

	clock_gettime(CLOCK_MONOTONIC, &now);
	return (fix)((now.tv_sec - timer_start.tv_sec) * 65536LL +
		(now.tv_nsec - timer_start.tv_nsec) * 65536LL / 1000000000);
}

fix timer_get_approx_seconds()
{
	return timer_get_fixed_seconds();
}
