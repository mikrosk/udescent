/* Keyboard stub: no keys */

#include "types.h"
#include "fix.h"
#include "key.h"

char keyd_repeat;
volatile unsigned char keyd_pressed[256];
volatile int keyd_time_when_last_pressed;

void key_init()
{
	keyd_repeat = 1;
}

void key_flush()
{
	memset((void *)keyd_pressed, 0, sizeof(keyd_pressed));
}

int key_getch()
{
	return 0;
}

int key_inkey()
{
	return 0;
}

int key_inkey_time(fix *time)
{
	(void)time;
	return 0;
}

char key_to_ascii(int keycode)
{
	(void)keycode;
	return 255;
}

fix key_down_time(int scancode)
{
	(void)scancode;
	return 0;
}

unsigned int key_down_count(int scancode)
{
	(void)scancode;
	return 0;
}
