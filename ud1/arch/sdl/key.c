/* Keyboard: SDL key events as PC scan codes, with the logic of bios/key.c */

#include <conio.h>

#include "sdlarch.h"
#include "types.h"
#include "fix.h"
#include "key.h"
#include "timer.h"
#include "gr.h"

#define KEY_BUFFER_SIZE 16

//-------- Variable accessed by outside functions ---------
char 				keyd_buffer_type;		// 0=No buffer, 1=buffer ASCII, 2=buffer scans
char 				keyd_repeat;
volatile unsigned char 	keyd_last_pressed;
volatile unsigned char 	keyd_last_released;
volatile unsigned char	keyd_pressed[256];
volatile int				keyd_time_when_last_pressed;

typedef struct keyboard	{
	unsigned short		keybuffer[KEY_BUFFER_SIZE];
	fix					time_pressed[KEY_BUFFER_SIZE];
	fix					TimeKeyWentDown[256];
	fix					TimeKeyHeldDown[256];
	unsigned int		NumDowns[256];
	unsigned int		NumUps[256];
	unsigned int 		keyhead, keytail;
} keyboard;

static keyboard key_data;

static unsigned char Installed=0;

unsigned char ascii_table[128] =
{ 255, 255, '1', '2', '3', '4', '5', '6', '7', '8', '9', '0', '-', '=',255,255,
  'q', 'w', 'e', 'r', 't', 'y', 'u', 'i', 'o', 'p', '[', ']', 255, 255,
  'a', 's', 'd', 'f', 'g', 'h', 'j', 'k', 'l', ';', 39, '`',
  255, '\\', 'z', 'x', 'c', 'v', 'b', 'n', 'm', ',', '.', '/', 255,'*',
  255, ' ', 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255,255,255,
  255, 255, 255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,
  255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,
  255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,
  255,255,255,255,255,255,255,255 };

unsigned char shifted_ascii_table[128] =
{ 255, 255, '!', '@', '#', '$', '%', '^', '&', '*', '(', ')', '_', '+',255,255,
  'Q', 'W', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P', '{', '}', 255, 255,
  'A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L', ':', '"', '~',
  255, '|', 'Z', 'X', 'C', 'V', 'B', 'N', 'M', '<', '>', '?', 255,255,
  255, ' ', 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255,255,255,
  255, 255, 255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,
  255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,
  255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,
  255,255,255,255,255,255,255,255 };

static const struct {
	SDLKey sym;
	ubyte scancode;
} key_map[] = {
	{ SDLK_ESCAPE, KEY_ESC }, { SDLK_1, KEY_1 }, { SDLK_2, KEY_2 }, { SDLK_3, KEY_3 },
	{ SDLK_4, KEY_4 }, { SDLK_5, KEY_5 }, { SDLK_6, KEY_6 }, { SDLK_7, KEY_7 },
	{ SDLK_8, KEY_8 }, { SDLK_9, KEY_9 }, { SDLK_0, KEY_0 }, { SDLK_MINUS, KEY_MINUS },
	{ SDLK_EQUALS, KEY_EQUAL }, { SDLK_BACKSPACE, KEY_BACKSP }, { SDLK_TAB, KEY_TAB },
	{ SDLK_q, KEY_Q }, { SDLK_w, KEY_W }, { SDLK_e, KEY_E }, { SDLK_r, KEY_R },
	{ SDLK_t, KEY_T }, { SDLK_y, KEY_Y }, { SDLK_u, KEY_U }, { SDLK_i, KEY_I },
	{ SDLK_o, KEY_O }, { SDLK_p, KEY_P }, { SDLK_LEFTBRACKET, KEY_LBRACKET },
	{ SDLK_RIGHTBRACKET, KEY_RBRACKET }, { SDLK_RETURN, KEY_ENTER }, { SDLK_LCTRL, KEY_LCTRL },
	{ SDLK_a, KEY_A }, { SDLK_s, KEY_S }, { SDLK_d, KEY_D }, { SDLK_f, KEY_F },
	{ SDLK_g, KEY_G }, { SDLK_h, KEY_H }, { SDLK_j, KEY_J }, { SDLK_k, KEY_K },
	{ SDLK_l, KEY_L }, { SDLK_SEMICOLON, KEY_SEMICOL }, { SDLK_QUOTE, KEY_RAPOSTRO },
	{ SDLK_BACKQUOTE, KEY_LAPOSTRO }, { SDLK_LSHIFT, KEY_LSHIFT }, { SDLK_BACKSLASH, KEY_SLASH },
	{ SDLK_z, KEY_Z }, { SDLK_x, KEY_X }, { SDLK_c, KEY_C }, { SDLK_v, KEY_V },
	{ SDLK_b, KEY_B }, { SDLK_n, KEY_N }, { SDLK_m, KEY_M }, { SDLK_COMMA, KEY_COMMA },
	{ SDLK_PERIOD, KEY_PERIOD }, { SDLK_SLASH, KEY_DIVIDE }, { SDLK_RSHIFT, KEY_RSHIFT },
	{ SDLK_KP_MULTIPLY, KEY_PADMULTIPLY }, { SDLK_LALT, KEY_LALT }, { SDLK_SPACE, KEY_SPACEBAR },
	{ SDLK_CAPSLOCK, KEY_CAPSLOCK }, { SDLK_F1, KEY_F1 }, { SDLK_F2, KEY_F2 },
	{ SDLK_F3, KEY_F3 }, { SDLK_F4, KEY_F4 }, { SDLK_F5, KEY_F5 }, { SDLK_F6, KEY_F6 },
	{ SDLK_F7, KEY_F7 }, { SDLK_F8, KEY_F8 }, { SDLK_F9, KEY_F9 }, { SDLK_F10, KEY_F10 },
	{ SDLK_NUMLOCK, KEY_NUMLOCK }, { SDLK_SCROLLOCK, KEY_SCROLLOCK },
	{ SDLK_KP7, KEY_PAD7 }, { SDLK_KP8, KEY_PAD8 }, { SDLK_KP9, KEY_PAD9 },
	{ SDLK_KP_MINUS, KEY_PADMINUS }, { SDLK_KP4, KEY_PAD4 }, { SDLK_KP5, KEY_PAD5 },
	{ SDLK_KP6, KEY_PAD6 }, { SDLK_KP_PLUS, KEY_PADPLUS }, { SDLK_KP1, KEY_PAD1 },
	{ SDLK_KP2, KEY_PAD2 }, { SDLK_KP3, KEY_PAD3 }, { SDLK_KP0, KEY_PAD0 },
	{ SDLK_KP_PERIOD, KEY_PADPERIOD }, { SDLK_F11, KEY_F11 }, { SDLK_F12, KEY_F12 },
	{ SDLK_KP_ENTER, KEY_PADENTER }, { SDLK_RCTRL, KEY_RCTRL }, { SDLK_KP_DIVIDE, KEY_PADDIVIDE },
	{ SDLK_PRINT, KEY_PRINT_SCREEN }, { SDLK_RALT, KEY_RALT }, { SDLK_MODE, KEY_RALT },
	{ SDLK_HOME, KEY_HOME }, { SDLK_UP, KEY_UP }, { SDLK_PAGEUP, KEY_PAGEUP },
	{ SDLK_LEFT, KEY_LEFT }, { SDLK_RIGHT, KEY_RIGHT }, { SDLK_END, KEY_END },
	{ SDLK_DOWN, KEY_DOWN }, { SDLK_PAGEDOWN, KEY_PAGEDOWN }, { SDLK_INSERT, KEY_INSERT },
	{ SDLK_DELETE, KEY_DELETE },
};

extern char key_to_ascii(int keycode )
{
	int shifted;

	shifted = keycode & KEY_SHIFTED;
	keycode &= 0xFF;

	if ( keycode>=127 )
		return 255;

	if (shifted)
		return shifted_ascii_table[keycode];
	else
		return ascii_table[keycode];
}

void key_flush()
{
	int i;
	fix CurTime;

	sdl_pump_events();

	key_data.keyhead = key_data.keytail = 0;

	//Clear the keyboard buffer
	for (i=0; i<KEY_BUFFER_SIZE; i++ )	{
		key_data.keybuffer[i] = 0;
		key_data.time_pressed[i] = 0;
	}

	//Clear the keyboard array

	CurTime =timer_get_fixed_secondsX();

	for (i=0; i<256; i++ )	{
		keyd_pressed[i] = 0;
		key_data.TimeKeyWentDown[i] = CurTime;
		key_data.TimeKeyHeldDown[i] = 0;
		key_data.NumDowns[i]=0;
		key_data.NumUps[i]=0;
	}
}

int add_one( int n )
{
	n++;
	if ( n >= KEY_BUFFER_SIZE ) n=0;
	return n;
}

// Returns 1 if character waiting... 0 otherwise
int key_checkch()
{
	int is_one_waiting = 0;

	sdl_pump_events();
	if (key_data.keytail!=key_data.keyhead)
		is_one_waiting = 1;
	return is_one_waiting;
}

int key_inkey()
{
	int key = 0;

	sdl_pump_events();
	if (key_data.keytail!=key_data.keyhead)	{
		key = key_data.keybuffer[key_data.keyhead];
		key_data.keyhead = add_one(key_data.keyhead);
	}
	return key;
}

int key_inkey_time(fix * time)
{
	int key = 0;

	sdl_pump_events();
	if (key_data.keytail!=key_data.keyhead)	{
		key = key_data.keybuffer[key_data.keyhead];
		*time = key_data.time_pressed[key_data.keyhead];
		key_data.keyhead = add_one(key_data.keyhead);
	}
	return key;
}

// If not installed, uses BIOS and returns getch();
//	Else returns pending key (or waits for one if none waiting).
int key_getch()
{
	if (!Installed)
		return getch();

	gr_show_screen();
	while (!key_checkch())
		SDL_Delay(1);

	return key_inkey();
}

unsigned int key_get_shift_status()
{
	unsigned int shift_status = 0;

	if ( keyd_pressed[KEY_LSHIFT] || keyd_pressed[KEY_RSHIFT] )
		shift_status |= KEY_SHIFTED;

	if ( keyd_pressed[KEY_LALT] || keyd_pressed[KEY_RALT] )
		shift_status |= KEY_ALTED;

	if ( keyd_pressed[KEY_LCTRL] || keyd_pressed[KEY_RCTRL] )
		shift_status |= KEY_CTRLED;

#ifndef NDEBUG
	if (keyd_pressed[KEY_DELETE])
		shift_status |=KEY_DEBUGGED;
#endif

	return shift_status;
}

// Returns the number of seconds this key has been down since last call.
fix key_down_time(int scancode)	{
	fix time_down, time;

	if ((scancode<0)|| (scancode>255)) return 0;

	sdl_pump_events();

	if ( !keyd_pressed[scancode] )	{
		time_down = key_data.TimeKeyHeldDown[scancode];
		key_data.TimeKeyHeldDown[scancode] = 0;
	} else	{
		time = timer_get_fixed_secondsX();
		time_down =  time - key_data.TimeKeyWentDown[scancode];
		key_data.TimeKeyWentDown[scancode] = time;
	}

	return time_down;
}

// Returns number of times key has went from up to down since last call.
unsigned int key_down_count(int scancode)	{
	int n;

	if ((scancode<0)|| (scancode>255)) return 0;

	sdl_pump_events();
	n = key_data.NumDowns[scancode];
	key_data.NumDowns[scancode] = 0;

	return n;
}


static void key_handler(unsigned char scancode, unsigned char breakbit)
{
	unsigned char temp;
	unsigned short keycode;

	if (breakbit)	{
		// Key going up
		keyd_last_released = scancode;
		keyd_pressed[scancode] = 0;
		key_data.NumUps[scancode]++;
		key_data.TimeKeyHeldDown[scancode] += timer_get_fixed_secondsX() - key_data.TimeKeyWentDown[scancode];
	} else {
		// Key going down
		keyd_last_pressed = scancode;
		keyd_time_when_last_pressed = timer_get_fixed_secondsX();
		if (!keyd_pressed[scancode])	{
			// First time down
			key_data.TimeKeyWentDown[scancode] = timer_get_fixed_secondsX();
			keyd_pressed[scancode] = 1;
			key_data.NumDowns[scancode]++;
#ifndef NDEBUG
			if ( (keyd_pressed[KEY_LSHIFT]) && (scancode == KEY_BACKSP) )
				keyd_pressed[KEY_LSHIFT] = 0;
#endif
		} else if (!keyd_repeat) {
			// Don't buffer repeating key if repeat mode is off
			scancode = 0xAA;
		}

		if ( scancode!=0xAA ) {
			keycode = scancode;

			if ( keyd_pressed[KEY_LSHIFT] || keyd_pressed[KEY_RSHIFT] )
				keycode |= KEY_SHIFTED;

			if ( keyd_pressed[KEY_LALT] || keyd_pressed[KEY_RALT] )
				keycode |= KEY_ALTED;

			if ( keyd_pressed[KEY_LCTRL] || keyd_pressed[KEY_RCTRL] )
				keycode |= KEY_CTRLED;

#ifndef NDEBUG
			if ( keyd_pressed[KEY_DELETE] )
				keycode |= KEY_DEBUGGED;
#endif

			temp = key_data.keytail+1;
			if ( temp >= KEY_BUFFER_SIZE ) temp=0;

			if (temp!=key_data.keyhead)	{
				key_data.keybuffer[key_data.keytail] = keycode;
				key_data.time_pressed[key_data.keytail] = keyd_time_when_last_pressed;
				key_data.keytail = temp;
			}
		}
	}
}

#ifdef __MINT__
// SDL gives the keypad the symbols of the main keys, only the Atari scan codes differ
static const ubyte atari_keypad[] = {		// 0x65 to 0x72
	KEY_PADDIVIDE, KEY_PADMULTIPLY, KEY_PAD7, KEY_PAD8, KEY_PAD9, KEY_PAD4, KEY_PAD5, KEY_PAD6,
	KEY_PAD1, KEY_PAD2, KEY_PAD3, KEY_PAD0, KEY_PADPERIOD, KEY_PADENTER,
};
#endif

static void key_sdl_event(SDL_Event *ev)
{
	static ubyte pause_held;
	unsigned i;

	if (ev->key.keysym.sym == SDLK_PAUSE) {
		// The keyboard sends make and break of Pause at once when it goes down, and never repeats it
		if (ev->type == SDL_KEYDOWN && !pause_held) {
			key_handler(KEY_PAUSE, 0);
			key_handler(KEY_PAUSE, 1);
		}
		pause_held = ev->type == SDL_KEYDOWN;
		return;
	}

#ifdef __MINT__
	i = ev->key.keysym.scancode;
	if (i == KEY_PADMINUS || i == KEY_PADPLUS || (i >= 0x65 && i <= 0x72)) {
		key_handler(i < 0x65 ? i : atari_keypad[i - 0x65], ev->type == SDL_KEYUP);
		return;
	}
#endif

	for (i = 0; i < sizeof(key_map) / sizeof(key_map[0]); i++)
		if (key_map[i].sym == ev->key.keysym.sym) {
			key_handler(key_map[i].scancode, ev->type == SDL_KEYUP);
			return;
		}
}

void key_init()
{
	// Initialize queue

	keyd_time_when_last_pressed = timer_get_fixed_seconds();
	keyd_buffer_type = 1;
	keyd_repeat = 1;

	// Clear the keyboard array
	key_flush();

	if (Installed) return;
	Installed = 1;

	// SDL has keys only with its video, which gr_init starts later. Without the
	// variable, SDL reports Caps Lock and Num Lock as held while their light is on.
	SDL_putenv("SDL_DISABLE_LOCK_KEYS=1");
	sdl_init_subsystem(SDL_INIT_VIDEO);
	SDL_EnableKeyRepeat(SDL_DEFAULT_REPEAT_DELAY, SDL_DEFAULT_REPEAT_INTERVAL);
	sdl_event_hook[SDL_KEYDOWN] = key_sdl_event;
	sdl_event_hook[SDL_KEYUP] = key_sdl_event;

	atexit( key_close );
}

void key_close()
{
	if (!Installed) return;
	Installed = 0;

	sdl_event_hook[SDL_KEYDOWN] = NULL;
	sdl_event_hook[SDL_KEYUP] = NULL;
}
