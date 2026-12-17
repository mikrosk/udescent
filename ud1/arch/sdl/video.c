/* Video: VGA memory, DAC and retrace emulated, shown through an SDL surface */

#include "sdlarch.h"
#include "types.h"
#include "fix.h"
#include "gr.h"
#include "grdef.h"
#include "palette.h"
#include "error.h"
#include "dpmi.h"

/* Enough for two pages of 640x480 */
#define VIDEO_MEMORY_SIZE	(640 * 960)

static ubyte video_memory[VIDEO_MEMORY_SIZE];
unsigned char *gr_video_memory = video_memory;

char gr_pal_default[768];
int gr_installed = 0;

static SDL_Surface *screen;
static int mode_w, mode_h;		/* size of the mode the game has set */
static int screen_start;		/* offset of the shown page */

static ubyte dac[768];
static int dac_dirty = 1;
static int dac_read_index, dac_write_index;

static Uint32 shown_retrace;

#ifdef DEBUG
static char *dump_dir;
static int dump_every = 1;
static int dump_count;

static void video_dump(void)
{
	char name[1024];
	FILE *f;
	int y;

	if (dump_count++ % dump_every)
		return;
	sprintf(name, "%.1000s/%06d.raw", dump_dir, dump_count - 1);
	if ((f = fopen(name, "wb")) == NULL)
		return;
	for (y = 0; y < screen->h; y++)
		fwrite((ubyte *)screen->pixels + y * screen->pitch, 1, screen->w, f);
	fwrite(dac, 1, sizeof(dac), f);
	fclose(f);
}
#endif

/* Vertical retraces since SDL started, 70 per second */
static Uint32 retrace_count(void)
{
	Uint32 t = SDL_GetTicks();

	return t / 100 * 7 + t % 100 * 7 / 100;
}

static void wait_retrace(void)
{
	Uint32 n = retrace_count() + 1;
	Uint32 next = n / 7 * 100 + (n % 7 * 100 + 6) / 7;
	Sint32 left;

	while ((left = (Sint32)(next - SDL_GetTicks())) > 0)
		SDL_Delay(left);
}

static void video_show(void)
{
	SDL_Color c[256];
	ubyte *src, *dst;
	int x, y;

	if (dac_dirty) {
		for (x = 0; x < 256; x++) {
			c[x].r = (dac[x * 3] << 2) | (dac[x * 3] >> 4);
			c[x].g = (dac[x * 3 + 1] << 2) | (dac[x * 3 + 1] >> 4);
			c[x].b = (dac[x * 3 + 2] << 2) | (dac[x * 3 + 2] >> 4);
		}
		SDL_SetColors(screen, c, 0, 256);
		dac_dirty = 0;
	}

	if (SDL_MUSTLOCK(screen) && SDL_LockSurface(screen) < 0)
		return;
	src = video_memory + screen_start;
	for (y = 0; y < screen->h; y++) {
		dst = (ubyte *)screen->pixels + y * screen->pitch;
		if (screen->w > mode_w)
			for (x = 0; x < mode_w; x++, dst += 2)
				dst[0] = dst[1] = src[x];
		else
			memcpy(dst, src, mode_w);
		if (mode_h != 100 || (y & 1))
			src += mode_w;
	}
#ifdef DEBUG
	if (dump_dir)
		video_dump();
#endif
	if (SDL_MUSTLOCK(screen))
		SDL_UnlockSurface(screen);
	SDL_UpdateRect(screen, 0, 0, 0, 0);
}

/* Shows video memory once per retrace, as the VGA scans it out */
void video_update(void)
{
	Uint32 n;

	if (!screen)
		return;
	n = retrace_count();
	if (n != shown_retrace) {
		shown_retrace = n;
		video_show();
	}
}

/* Returns at the start of the next vertical retrace */
void gr_sync_display()
{
	wait_retrace();
	sdl_pump_events();
}

/* The modes of the original's command line; 19 is 320x100 */
static int mode_size(int mode, int *w, int *h)
{
	*w = 320;
	switch (mode) {
	case 19:		*h = 100; break;
	case SM_320x200C:	*h = 200; break;
	case SM_320x240U:	*h = 240; break;
	case SM_320x400U:	*h = 400; break;
	case SM_640x400V:	*w = 640; *h = 400; break;
	case SM_640x480V:	*w = 640; *h = 480; break;
	default:
		return 0;
	}
	return 1;
}

int gr_check_mode(int mode)
{
	int w, h;

	return mode_size(mode, &w, &h) ? 0 : 11;
}

/* 320x100 is shown with doubled lines, 320x400 with doubled columns */
static void set_window(int w, int h)
{
	if (h == 100)
		h = 200;
	if (h == 400)
		w = 640;
	if (screen && screen->w == w && screen->h == h)
		return;
	screen = SDL_SetVideoMode(w, h, 8, SDL_SWSURFACE | SDL_HWPALETTE | (screen ? screen->flags & SDL_FULLSCREEN : 0));
	if (!screen)
		Error("SDL_SetVideoMode: %s", SDL_GetError());
	SDL_WM_SetCaption("Descent", "Descent");
	dac_dirty = 1;
}

int gr_set_mode(int mode)
{
	int w, h;

	if (mode == SM_ORIGINAL)
		return 0;
	if (!mode_size(mode, &w, &h))
		return 11;

	set_window(w, h);
	mode_w = w;
	mode_h = h;
	screen_start = 0;
	memset(video_memory, 0, sizeof(video_memory));

	gr_palette_clear();

	memset(grd_curscreen, 0, sizeof(grs_screen));
	grd_curscreen->sc_mode = mode;
	grd_curscreen->sc_w = w;
	grd_curscreen->sc_h = h;
	grd_curscreen->sc_aspect = fixdiv(grd_curscreen->sc_w * 3, grd_curscreen->sc_h * 4);
	grd_curscreen->sc_canvas.cv_bitmap.bm_x = 0;
	grd_curscreen->sc_canvas.cv_bitmap.bm_y = 0;
	grd_curscreen->sc_canvas.cv_bitmap.bm_w = w;
	grd_curscreen->sc_canvas.cv_bitmap.bm_h = h;
	grd_curscreen->sc_canvas.cv_bitmap.bm_rowsize = w;
	grd_curscreen->sc_canvas.cv_bitmap.bm_type = BM_LINEAR;
	grd_curscreen->sc_canvas.cv_bitmap.bm_data = gr_video_memory;
	gr_set_current_canvas(NULL);
	return 0;
}

int gr_close()
{
	if (gr_installed) {
		gr_installed = 0;
		free(grd_curscreen);
		grd_curscreen = NULL;
		screen = NULL;
		SDL_QuitSubSystem(SDL_INIT_VIDEO);
	}
	return 0;
}

int gr_init(int mode)
{
	int org_gamma;
	int retcode;

	if (gr_installed)
		return 1;

	sdl_init_subsystem(SDL_INIT_VIDEO);
#ifdef DEBUG
	dump_dir = getenv("UD1_DUMP");
	if (getenv("UD1_DUMP_EVERY") && atoi(getenv("UD1_DUMP_EVERY")) > 0)
		dump_every = atoi(getenv("UD1_DUMP_EVERY"));
#endif

	gr_palette_read((ubyte *)gr_pal_default);
	gr_palette_faded_out = 0;
	org_gamma = gr_palette_get_gamma();
	gr_palette_set_gamma(0);
	gr_palette_fade_out((ubyte *)gr_pal_default, 32, 0);
	gr_palette_clear();
	gr_palette_set_gamma(org_gamma);
	gr_sync_display();
	gr_sync_display();

	grd_curscreen = (grs_screen *)malloc(sizeof(grs_screen));
	memset(grd_curscreen, 0, sizeof(grs_screen));

	if ((retcode = gr_set_mode(mode)) != 0)
		return retcode;

	grd_curscreen->sc_canvas.cv_color = 0;
	grd_curscreen->sc_canvas.cv_drawmode = 0;
	grd_curscreen->sc_canvas.cv_font = NULL;
	grd_curscreen->sc_canvas.cv_font_fg_color = 0;
	grd_curscreen->sc_canvas.cv_font_bg_color = 0;
	gr_set_current_canvas(&grd_curscreen->sc_canvas);

	if (!dpmi_allocate_selector(&gr_fade_table, 256 * GR_FADE_LEVELS, &gr_fade_table_selector))
		Error("Error allocating fade table selector!");

	if (!dpmi_allocate_selector(&gr_palette, 256 * 3, &gr_palette_selector))
		Error("Error allocating palette selector!");

	gr_installed = 1;
	atexit((void (*)(void))gr_close);
	return 0;
}

/* VGA DAC ports 3C7h-3C9h; the pel mask is always FFh */
unsigned outp(unsigned port, unsigned value)
{
	switch (port) {
	case 0x3c7:
		dac_read_index = (value & 0xff) * 3;
		break;
	case 0x3c8:
		dac_write_index = (value & 0xff) * 3;
		break;
	case 0x3c9:
		dac[dac_write_index] = value & 63;
		dac_write_index = (dac_write_index + 1) % 768;
		dac_dirty = 1;
		break;
	}
	return value;
}

unsigned inp(unsigned port)
{
	unsigned v;

	switch (port) {
	case 0x3c9:
		v = dac[dac_read_index];
		dac_read_index = (dac_read_index + 1) % 768;
		return v;
	}
	return 0;
}

/* Mode X and VESA entry points; only linear modes exist here */
void gr_modex_setplane(short plane)
{
	(void)plane;
}

void gr_modex_setstart(short x, short y, int wait_for_retrace)
{
	screen_start = y * mode_w + x;
	if (wait_for_retrace)
		gr_sync_display();
}

void gr_modex_uscanline(short x1, short x2, short y, unsigned char color)
{
	(void)x1; (void)x2; (void)y; (void)color;
}

void gr_modex_line()
{
}

void gr_vesa_setpage(int page)
{
	(void)page;
}

void gr_vesa_incpage()
{
}

void gr_vesa_setstart(short x, short y)
{
	(void)x; (void)y;
}

void gr_vesa_scanline(short x1, short x2, short y, unsigned char color)
{
	(void)x1; (void)x2; (void)y; (void)color;
}

void gr_vesa_pixel(unsigned char color, unsigned int offset)
{
	(void)color; (void)offset;
}

void gr_vesa_bitmap(grs_bitmap *source, grs_bitmap *dest, int x, int y)
{
	(void)source; (void)dest; (void)x; (void)y;
}
