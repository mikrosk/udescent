/* Joystick: the first SDL joystick read as the PC game port, with the logic of bios/joyc.c */

#include "sdlarch.h"
#include "types.h"
#include "fix.h"
#include "joy.h"
#include "kconfig.h"

// Axis time of a 100 kohm game port stick in timer counts: 24.2 us + 0.011 us/ohm
#define JOY_RAW_MIN	29
#define JOY_RAW_MAX	1341

char joy_installed = 0;
char joy_present = 0;

#define MAX_BUTTONS 20

typedef struct Button_info {
	ubyte		ignore;
	ubyte		state;
	ubyte		last_state;
	int		timedown;
	ubyte		downcount;
	ubyte		upcount;
} Button_info;

typedef struct Joy_info {
	ubyte			present_mask;
	ubyte			slow_read;
	int			max_timer;
	Button_info	buttons[MAX_BUTTONS];
	int			axis_min[4];
	int			axis_center[4];
	int			axis_max[4];
} Joy_info;

Joy_info joystick;

static SDL_Joystick *sdl_joystick;

extern void timer_set_joyhandler( void (*joy_handler)() );
extern void timer_run_due_ticks(void);

static Uint8 joy_sdl_hat(void)
{
	if (SDL_JoystickNumHats(sdl_joystick) < 1)
		return SDL_HAT_CENTERED;
	return SDL_JoystickGetHat(sdl_joystick, 0);
}

// The four button lines of the port. The Flightstick Pro sends its hat as button combinations.
static ubyte joy_sdl_buttons(void)
{
	ubyte value = 0;
	Uint8 hat;
	int i;

	if (!sdl_joystick)
		return 0;

	SDL_JoystickUpdate();
	for (i = 0; i < 4 && i < SDL_JoystickNumButtons(sdl_joystick); i++)
		if (SDL_JoystickGetButton(sdl_joystick, i))
			value |= 1 << i;

	if (Config_control_type == CONTROL_FLIGHTSTICK_PRO) {
		hat = joy_sdl_hat();
		if (hat & SDL_HAT_UP)
			value = 15;
		else if (hat & SDL_HAT_DOWN)
			value = 7;
		else if (hat & SDL_HAT_LEFT)
			value = 3;
		else if (hat & SDL_HAT_RIGHT)
			value = 11;
	}
	return value;
}

// One axis of the port. A lone third SDL axis is a throttle, which game port
// sticks have on Y2; the Thrustmaster FCS has its hat on Y2 as a resistance.
static int joy_sdl_axis(int channel, int *value)
{
	int n, axis, percent;
	Uint8 hat;

	n = SDL_JoystickNumAxes(sdl_joystick);

	if (channel == 3 && Config_control_type == CONTROL_THRUSTMASTER_FCS) {
		hat = joy_sdl_hat();
		if (hat & SDL_HAT_UP)
			percent = 0;
		else if (hat & SDL_HAT_DOWN)
			percent = 50;
		else if (hat & SDL_HAT_LEFT)
			percent = 75;
		else if (hat & SDL_HAT_RIGHT)
			percent = 25;
		else
			percent = 100;
		*value = JOY_RAW_MIN + (JOY_RAW_MAX - JOY_RAW_MIN) * percent / 100;
		return 1;
	}

	axis = channel;
	if (n == 3 && channel == 2)
		return 0;
	if (n == 3 && channel == 3)
		axis = 2;
	if (axis >= n)
		return 0;

	*value = JOY_RAW_MIN + (SDL_JoystickGetAxis(sdl_joystick, axis) + 32768) * (JOY_RAW_MAX - JOY_RAW_MIN) / 65535;
	return 1;
}

void joy_get_cal_vals(int *axis_min, int *axis_center, int *axis_max)
{
	int i;

	for (i=0; i<4; i++)		{
		axis_min[i] = joystick.axis_min[i];
		axis_center[i] = joystick.axis_center[i];
		axis_max[i] = joystick.axis_max[i];
	}
}

void joy_set_cal_vals(int *axis_min, int *axis_center, int *axis_max)
{
	int i;

	for (i=0; i<4; i++)		{
		joystick.axis_min[i] = axis_min[i];
		joystick.axis_center[i] = axis_center[i];
		joystick.axis_max[i] = axis_max[i];
	}
}


ubyte joy_get_present_mask()	{
	return joystick.present_mask;
}

void joy_set_timer_rate(int max_value )	{
	joystick.max_timer = max_value;
}

void joy_flush()	{
	int i;

	if (!joy_installed) return;

	timer_run_due_ticks();
	for (i=0; i<MAX_BUTTONS; i++ )	{
		joystick.buttons[i].ignore = 0;
		joystick.buttons[i].state = 0;
		joystick.buttons[i].timedown = 0;
		joystick.buttons[i].downcount = 0;
		joystick.buttons[i].upcount = 0;
	}

}

void joy_handler(int ticks_this_time)	{
	ubyte value;
	int i, state;
	Button_info * button;

	value = joy_sdl_buttons();

	for (i=0; i<MAX_BUTTONS; i++ )	{
		button = &joystick.buttons[i];
		if (!button->ignore) {
			if ( i < 5 )
				state = (value >> i) & 1;
			else if (i==(value+4))
				state = 1;
			else
				state = 0;

			if ( button->last_state == state )	{
				if (state) button->timedown += ticks_this_time;
			} else {
				if (state)	{
					button->downcount += state;
					button->state = 1;
				} else {
					button->upcount += button->state;
					button->state = 0;
				}
				button->last_state = state;
			}
		}
	}
}

ubyte joy_read_raw_buttons()	{
	return joy_sdl_buttons();
}

void joy_set_slow_reading(int flag)
{
	joystick.slow_read |= flag;
	joy_set_cen();
}

ubyte joystick_read_raw_axis( ubyte mask, int * axis )
{
	ubyte read_masks;
	int c;

	axis[0] = 0; axis[1] = 0;
	axis[2] = 0; axis[3] = 0;

	if (!joy_installed) return 0;

	read_masks = 0;

	mask &= joystick.present_mask;			// Don't read non-present channels
	if ( mask==0 )	{
		return 0;		// Don't read if no stick connected.
	}

	if (!sdl_joystick) return 0;

	SDL_JoystickUpdate();
	for (c=0; c<4; c++ )
		if ( (mask & (1 << c)) && joy_sdl_axis(c, &axis[c]) )
			read_masks |= 1 << c;

	return read_masks;
}

int joy_init()
{
	int i;
	int temp_axis[4];

	joy_flush();

	for (i=0; i<MAX_BUTTONS; i++ )
		joystick.buttons[i].last_state = 0;

	if ( !joy_installed )	{
		joy_present = 0;
		joy_installed = 1;
		joystick.slow_read = 0;

		sdl_init_subsystem(0);
		if (SDL_InitSubSystem(SDL_INIT_JOYSTICK) == 0 && SDL_NumJoysticks() > 0) {
			sdl_joystick = SDL_JoystickOpen(0);
			SDL_JoystickEventState(SDL_IGNORE);
		}

		timer_set_joyhandler(joy_handler);
	}

	// Do initial cheapy calibration...
	joystick.present_mask = JOY_ALL_AXIS;		// Assume they're all present
	joystick.present_mask = joystick_read_raw_axis( JOY_ALL_AXIS, temp_axis );

	if ( joystick.present_mask & 3 )
		joy_present = 1;
	else
		joy_present = 0;

	return joy_present;
}

void joy_set_cen()
{
	joystick.present_mask = JOY_ALL_AXIS;		// Assume they're all present
	joystick.present_mask = joystick_read_raw_axis( JOY_ALL_AXIS, joystick.axis_center );

	if ( joystick.present_mask & 3 )
		joy_present = 1;
	else
		joy_present = 0;
}

int joy_get_scaled_reading( int raw, int axn )
{
	int x, d;

	// Make sure it's calibrated properly.
	if ( joystick.axis_center[axn] - joystick.axis_min[axn] < 5 ) return 0;
	if ( joystick.axis_max[axn] - joystick.axis_center[axn] < 5 ) return 0;

	raw -= joystick.axis_center[axn];

	if ( raw < 0 )	{
		d = joystick.axis_center[axn]-joystick.axis_min[axn];
	} else {
		d = joystick.axis_max[axn]-joystick.axis_center[axn];
	}

	if ( d )
		x = (raw << 7) / d;
	else
		x = 0;

	if ( x < -128 ) x = -128;
	if ( x > 127 ) x = 127;

	return x;
}

void joy_get_pos( int *x, int *y )
{
	ubyte flags;
	int axis[4];

	if ((!joy_installed)||(!joy_present)) { *x=*y=0; return; }

	flags=joystick_read_raw_axis( JOY_1_X_AXIS+JOY_1_Y_AXIS, axis );

	if ( flags & JOY_1_X_AXIS )
		*x = joy_get_scaled_reading( axis[0], 0 );
	else
		*x = 0;

	if ( flags & JOY_1_Y_AXIS )
		*y = joy_get_scaled_reading( axis[1], 1 );
	else
		*y = 0;
}

int joy_get_btns()
{
	if ((!joy_installed)||(!joy_present)) return 0;

	return joy_read_raw_buttons();
}

int joy_get_button_state( int btn )
{
	int count;

	if ((!joy_installed)||(!joy_present)) return 0;

	if ( btn >= MAX_BUTTONS ) return 0;

	timer_run_due_ticks();
	count = joystick.buttons[btn].state;

	return  count;
}

int joy_get_button_down_cnt( int btn )
{
	int count;

	if ((!joy_installed)||(!joy_present)) return 0;
	if ( btn >= MAX_BUTTONS ) return 0;

	timer_run_due_ticks();
	count = joystick.buttons[btn].downcount;
	joystick.buttons[btn].downcount = 0;

	return count;
}


fix joy_get_button_down_time( int btn )
{
	fix count;

	if ((!joy_installed)||(!joy_present)) return 0;
	if ( btn >= MAX_BUTTONS ) return 0;

	timer_run_due_ticks();
	count = joystick.buttons[btn].timedown;
	joystick.buttons[btn].timedown = 0;

	return fixmuldiv(count, 65536, 1193180 );
}

void joy_set_btn_values( int btn, int state, fix timedown, int downcount, int upcount )
{
	joystick.buttons[btn].ignore = 1;
	joystick.buttons[btn].state = state;
	joystick.buttons[btn].timedown = fixmuldiv( timedown, 1193180, 65536 );
	joystick.buttons[btn].downcount = downcount;
	joystick.buttons[btn].upcount = upcount;
}
