/* Joystick stub: no joystick */

#include "types.h"
#include "fix.h"
#include "joy.h"

char joy_present = 0;

int joy_init()
{
	return 0;
}

void joy_set_cen()
{
}

void joy_get_pos(int *x, int *y)
{
	*x = *y = 0;
}

int joy_get_btns()
{
	return 0;
}

int joy_get_button_down_cnt(int btn)
{
	(void)btn;
	return 0;
}

fix joy_get_button_down_time(int btn)
{
	(void)btn;
	return 0;
}

ubyte joystick_read_raw_axis(ubyte mask, int *axis)
{
	int i;

	(void)mask;
	for (i = 0; i < 4; i++)
		axis[i] = 0;
	return 0;
}

void joy_flush()
{
}

ubyte joy_get_present_mask()
{
	return 0;
}

void joy_set_timer_rate(int max_value)
{
	(void)max_value;
}

int joy_get_button_state(int btn)
{
	(void)btn;
	return 0;
}

void joy_get_cal_vals(int *axis_min, int *axis_center, int *axis_max)
{
	int i;

	for (i = 0; i < 4; i++)
		axis_min[i] = axis_center[i] = axis_max[i] = 0;
}

void joy_set_cal_vals(int *axis_min, int *axis_center, int *axis_max)
{
	(void)axis_min; (void)axis_center; (void)axis_max;
}

void joy_set_btn_values(int btn, int state, fix timedown, int downcount, int upcount)
{
	(void)btn; (void)state; (void)timedown; (void)downcount; (void)upcount;
}

int joy_get_scaled_reading(int raw, int axn)
{
	(void)raw; (void)axn;
	return 0;
}

void joy_set_slow_reading(int flag)
{
	(void)flag;
}
