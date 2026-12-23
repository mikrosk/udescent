/* Joystick: the stick in Atari joystick port 1 and the Jagpad in enhanced port A,
 * read together as one PC game port stick with the logic of bios/joyc.c. Both
 * report directions only, which become the X and Y axes. */

#include <string.h>

#include "sdlarch.h"
#include "types.h"
#include "fix.h"
#include "joy.h"

// Axis time of a 100 kohm game port stick in timer counts: 24.2 us + 0.011 us/ohm
#define JOY_RAW_MIN	29
#define JOY_RAW_MAX	1341

char joy_installed = 0;
char joy_present = 0;

typedef struct Button_info {
	ubyte		state;
	ubyte		last_state;
	int		timedown;
	ubyte		downcount;
	ubyte		upcount;
} Button_info;

typedef struct Joy_info {
	ubyte			present_mask;
	int			max_timer;
	Button_info	buttons[JOY_MAX_BUTTONS];
	int			axis_min[4];
	int			axis_center[4];
	int			axis_max[4];
} Joy_info;

Joy_info joystick;

// SDL's names for the two devices
static const char *joy_sdl_names[] = { "Joystick port 1", "Joypad 0 port A" };
#define MAX_SDL_JOYSTICKS (sizeof(joy_sdl_names)/sizeof(*joy_sdl_names))

static SDL_Joystick *sdl_joysticks[MAX_SDL_JOYSTICKS];
static int n_sdl_joysticks;

extern void timer_set_joyhandler( void (*joy_handler)() );
extern void timer_run_due_ticks(void);

static Uint8 joy_sdl_hat(void)
{
	Uint8 hat = SDL_HAT_CENTERED;
	int i;

	for (i = 0; i < n_sdl_joysticks; i++)
		if (SDL_JoystickNumHats(sdl_joysticks[i]) > 0)
			hat |= SDL_JoystickGetHat(sdl_joysticks[i], 0);
	return hat;
}

// Button n of either device is button n
static uint joy_sdl_buttons(void)
{
	uint value = 0;
	int i, j;

	if (!n_sdl_joysticks)
		return 0;

	SDL_JoystickUpdate();
	for (j = 0; j < n_sdl_joysticks; j++)
		for (i = 0; i < JOY_MAX_BUTTONS && i < SDL_JoystickNumButtons(sdl_joysticks[j]); i++)
			if (SDL_JoystickGetButton(sdl_joysticks[j], i))
				value |= 1 << i;
	return value;
}

static int joy_sdl_axis(int channel, int *value)
{
	int percent;
	Uint8 hat;

	if (channel >= 2)
		return 0;

	hat = joy_sdl_hat();
	if (hat & (channel == 0 ? SDL_HAT_LEFT : SDL_HAT_UP))
		percent = 0;
	else if (hat & (channel == 0 ? SDL_HAT_RIGHT : SDL_HAT_DOWN))
		percent = 100;
	else
		percent = 50;
	*value = JOY_RAW_MIN + (JOY_RAW_MAX - JOY_RAW_MIN) * percent / 100;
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
	for (i=0; i<JOY_MAX_BUTTONS; i++ )	{
		joystick.buttons[i].state = 0;
		joystick.buttons[i].timedown = 0;
		joystick.buttons[i].downcount = 0;
		joystick.buttons[i].upcount = 0;
	}

}

void joy_handler(int ticks_this_time)	{
	uint value;
	int i, state;
	Button_info * button;

	value = joy_sdl_buttons();

	for (i=0; i<JOY_MAX_BUTTONS; i++ )	{
		button = &joystick.buttons[i];
		state = (value >> i) & 1;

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

uint joy_read_raw_buttons()	{
	return joy_sdl_buttons();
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

	if (!n_sdl_joysticks) return 0;

	SDL_JoystickUpdate();
	for (c=0; c<4; c++ )
		if ( (mask & (1 << c)) && joy_sdl_axis(c, &axis[c]) )
			read_masks |= 1 << c;

	return read_masks;
}

int joy_init()
{
	int i, j;
	int temp_axis[4];

	joy_flush();

	for (i=0; i<JOY_MAX_BUTTONS; i++ )
		joystick.buttons[i].last_state = 0;

	if ( !joy_installed )	{
		joy_present = 0;
		joy_installed = 1;

		sdl_init_subsystem(SDL_INIT_VIDEO);	// SDL lists joystick port 1 only after the video is up
		if (SDL_InitSubSystem(SDL_INIT_JOYSTICK) == 0) {
			for (i = 0; i < SDL_NumJoysticks(); i++)	{
				for (j = 0; j < MAX_SDL_JOYSTICKS; j++)
					if (!strcmp(SDL_JoystickName(i), joy_sdl_names[j]))
						break;
				if (j < MAX_SDL_JOYSTICKS && n_sdl_joysticks < MAX_SDL_JOYSTICKS)
					sdl_joysticks[n_sdl_joysticks++] = SDL_JoystickOpen(i);
			}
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

	if ( btn >= JOY_MAX_BUTTONS ) return 0;

	timer_run_due_ticks();
	count = joystick.buttons[btn].state;

	return  count;
}

int joy_get_button_down_cnt( int btn )
{
	int count;

	if ((!joy_installed)||(!joy_present)) return 0;
	if ( btn >= JOY_MAX_BUTTONS ) return 0;

	timer_run_due_ticks();
	count = joystick.buttons[btn].downcount;
	joystick.buttons[btn].downcount = 0;

	return count;
}


fix joy_get_button_down_time( int btn )
{
	fix count;

	if ((!joy_installed)||(!joy_present)) return 0;
	if ( btn >= JOY_MAX_BUTTONS ) return 0;

	timer_run_due_ticks();
	count = joystick.buttons[btn].timedown;
	joystick.buttons[btn].timedown = 0;

	return fixmuldiv(count, 65536, 1193180 );
}
