/* Mouse: SDL mouse events, with the logic of bios/mouse.c */

#include "sdlarch.h"
#include "types.h"
#include "fix.h"
#include "mouse.h"
#include "timer.h"

#define MOUSE_MAX_BUTTONS	11

typedef struct mouse_info {
	fix		ctime;
	ubyte		cyberman;
	int		num_buttons;
	ubyte		pressed[MOUSE_MAX_BUTTONS];
	fix		time_went_down[MOUSE_MAX_BUTTONS];
	fix		time_held_down[MOUSE_MAX_BUTTONS];
	uint		num_downs[MOUSE_MAX_BUTTONS];
	uint		num_ups[MOUSE_MAX_BUTTONS];
	int		dx, dy;			/* motion counters */
	int		delta_reads;		/* mouse_get_delta calls since mouse_flush */
	ubyte		grabbed;
} mouse_info;

static mouse_info Mouse;

static int Mouse_installed = 0;

static void mouse_handler(SDL_Event *ev)
{
	int button;

	if (ev->type == SDL_MOUSEMOTION) {
		Mouse.dx += ev->motion.xrel;
		Mouse.dy += ev->motion.yrel;
		return;
	}

	switch (ev->button.button) {
	case SDL_BUTTON_LEFT:	button = MB_LEFT;	break;
	case SDL_BUTTON_RIGHT:	button = MB_RIGHT;	break;
	case SDL_BUTTON_MIDDLE:	button = MB_MIDDLE;	break;
	default:		return;
	}

	Mouse.ctime = timer_get_fixed_secondsX();

	if (ev->type == SDL_MOUSEBUTTONDOWN)	{
		if (!Mouse.pressed[button])	{
			Mouse.pressed[button] = 1;
			Mouse.time_went_down[button] = Mouse.ctime;
		}
		Mouse.num_downs[button]++;
	} else {
		if (Mouse.pressed[button])	{
			Mouse.pressed[button] = 0;
			Mouse.time_held_down[button] += Mouse.ctime-Mouse.time_went_down[button];
		}
		Mouse.num_ups[button]++;
	}
}

static void mouse_grab(int grab)
{
	if (grab == Mouse.grabbed)
		return;
	// Grabbing waits until it succeeds, so only try with the input focus
	if (grab && !(SDL_GetAppState() & SDL_APPINPUTFOCUS))
		return;
	SDL_ShowCursor(grab ? SDL_DISABLE : SDL_ENABLE);
	SDL_WM_GrabInput(grab ? SDL_GRAB_ON : SDL_GRAB_OFF);
	Mouse.grabbed = grab;
}

//--------------------------------------------------------
// returns 0 if no mouse
//           else number of buttons
int mouse_init(int enable_cyberman)
{
	if (Mouse_installed)
		return Mouse.num_buttons;

	sdl_init_subsystem(SDL_INIT_VIDEO);

	Mouse.num_buttons = 3;
	Mouse.cyberman = 0;

	sdl_event_hook[SDL_MOUSEMOTION] = mouse_handler;
	sdl_event_hook[SDL_MOUSEBUTTONDOWN] = mouse_handler;
	sdl_event_hook[SDL_MOUSEBUTTONUP] = mouse_handler;

	Mouse_installed = 1;

	atexit( mouse_close );

	mouse_flush();

	return Mouse.num_buttons;
}



void mouse_close()
{
	if (Mouse_installed)	{
		Mouse_installed = 0;
		sdl_event_hook[SDL_MOUSEMOTION] = NULL;
		sdl_event_hook[SDL_MOUSEBUTTONDOWN] = NULL;
		sdl_event_hook[SDL_MOUSEBUTTONUP] = NULL;
		mouse_grab(0);
	}
}


// The motion counters are read while the game steers with the mouse; the
// input is grabbed from the second read after a flush until the next flush.
void mouse_get_delta( int *dx, int *dy )
{
	if (!Mouse_installed) {
		*dx = *dy = 0;
		return;
	}

	sdl_pump_events();
	*dx = (short)Mouse.dx;
	*dy = (short)Mouse.dy;
	Mouse.dx = Mouse.dy = 0;

	if (Mouse.delta_reads < 2)
		Mouse.delta_reads++;
	if (Mouse.delta_reads == 2)
		mouse_grab(1);
}

int mouse_get_btns()
{
	int i;
	uint flag=1;
	int status = 0;

	if (!Mouse_installed)
		return 0;

	sdl_pump_events();
	for (i=0; i<MOUSE_MAX_BUTTONS; i++ )	{
		if (Mouse.pressed[i])
			status |= flag;
		flag <<= 1;
	}
	return status;
}

void mouse_flush()
{
	int i;
	fix CurTime;

	if (!Mouse_installed)
		return;

	sdl_pump_events();

	//Clear the mouse data
	CurTime =timer_get_fixed_secondsX();
	for (i=0; i<MOUSE_MAX_BUTTONS; i++ )	{
		Mouse.pressed[i] = 0;
		Mouse.time_went_down[i] = CurTime;
		Mouse.time_held_down[i] = 0;
		Mouse.num_downs[i]=0;
		Mouse.num_ups[i]=0;
	}

	Mouse.delta_reads = 0;
	mouse_grab(0);
}


// Returns how many times this button has went down since last call.
int mouse_button_down_count(int button)
{
	int count;

	if (!Mouse_installed || (unsigned)button >= MOUSE_MAX_BUTTONS)
		return 0;

	sdl_pump_events();
	count = Mouse.num_downs[button];
	Mouse.num_downs[button]=0;

	return count;
}

// Returns 1 if this button is currently down
int mouse_button_state(int button)
{
	int state;

	if (!Mouse_installed || (unsigned)button >= MOUSE_MAX_BUTTONS)
		return 0;

	sdl_pump_events();
	state = Mouse.pressed[button];

	return state;
}



// Returns how long this button has been down since last call.
fix mouse_button_down_time(int button)
{
	fix time_down, time;

	if (!Mouse_installed || (unsigned)button >= MOUSE_MAX_BUTTONS)
		return 0;

	sdl_pump_events();
	if ( !Mouse.pressed[button] )	{
		time_down = Mouse.time_held_down[button];
		Mouse.time_held_down[button] = 0;
	} else	{
		time = timer_get_fixed_secondsX();
		time_down =  time - Mouse.time_went_down[button];
		Mouse.time_went_down[button] = time;
	}

	return time_down;
}

void mouse_get_cyberman_pos( int *x, int *y )
{
	*x = *y = 0;
}
