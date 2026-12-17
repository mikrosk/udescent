/* Video: the game's screen canvas shown through an SDL surface, VGA DAC emulated */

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

#ifdef SDL_TRIPLEBUF
#define VIDEO_BUFFERING		SDL_TRIPLEBUF
#else
#define VIDEO_BUFFERING		SDL_DOUBLEBUF
#endif

/*
 * The game draws straight into the SDL surface when SDL gives a software
 * surface that needs no locking. Otherwise it draws into video_memory: in
 * the 320x200 mode through the shadow surface, which is blitted to the
 * hardware surface, and in all other modes, where showing copies the page
 * the game has selected.
 */
static ubyte video_memory[VIDEO_MEMORY_SIZE];
unsigned char *gr_video_memory = video_memory;

char gr_pal_default[768];
int gr_installed = 0;

static SDL_Surface *screen;
static SDL_Surface *shadow;		/* video_memory as a surface, in front of a hardware screen */
static int mode_w, mode_h;		/* size of the mode the game has set */
static int paged;			/* the game draws pages into video_memory */
static int screen_start;		/* offset of the shown page in video_memory */

static ubyte dac[768];
static int dac_dirty = 1;
static int dac_read_index, dac_write_index;

#ifdef DEBUG
static int force_shadow;		/* UD1_SHADOW: the shadow surface in front of a software screen too */
static char *dump_dir;
static int dump_every = 1;
static int dump_count;

static void video_dump(SDL_Surface *s)
{
	char name[1024];
	FILE *f;
	int y;

	if (dump_count++ % dump_every)
		return;
	sprintf(name, "%.1000s/%06d.raw", dump_dir, dump_count - 1);
	if ((f = fopen(name, "wb")) == NULL)
		return;
	for (y = 0; y < s->h; y++)
		fwrite((ubyte *)s->pixels + y * s->pitch, 1, s->w, f);
	fwrite(dac, 1, sizeof(dac), f);
	fclose(f);
}
#endif

#ifndef __MINT__
/*
 * SDL_Flip returns at once on a surface without double or triple buffering
 * (X11, Wayland). There gr_sync_display waits for the next 1/70 s, the
 * vertical retrace rate of the VGA modes the fades and the automap were
 * made for, and loops that wait for input show at most once per 1/70 s.
 * On the Atari the flip always waits for the display: none of this exists.
 */
static int flip_waits;			/* SDL_Flip waits for the display */
static Uint32 paced_period;		/* period of the last paced show */

static void note_flip_waits(void)
{
	flip_waits = (screen->flags & SDL_DOUBLEBUF) == SDL_DOUBLEBUF;
}

/* 1/70 s periods since SDL started */
static Uint32 period_count(void)
{
	Uint32 t = SDL_GetTicks();

	return t / 100 * 7 + t % 100 * 7 / 100;
}

/* Has the paced show already flipped in this 1/70 s? */
static int shown_this_period(void)
{
	Uint32 n;

	if (flip_waits)
		return 0;
	n = period_count();
	if (n == paced_period)
		return 1;
	paced_period = n;
	return 0;
}

/* Waits for the next 1/70 s unless the flip waits for the display */
static void wait_period(void)
{
	Uint32 n, next;
	Sint32 left;

	if (flip_waits)
		return;
	n = period_count() + 1;
	next = n / 7 * 100 + (n % 7 * 100 + 6) / 7;
	while ((left = (Sint32)(next - SDL_GetTicks())) > 0)
		SDL_Delay(left);
}
#else
static void note_flip_waits(void) {}
static int shown_this_period(void) { return 0; }
static void wait_period(void) {}
#endif

/* Copies the shown page into the screen surface, with doubled columns if that is twice as wide, 320x100 with doubled lines */
static void copy_page(void)
{
	ubyte *src = video_memory + screen_start, *dst;
	int x, y;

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
}

void gr_show_screen(void)
{
	SDL_Color c[256];
	int x;

	if (!screen)
		return;
	if (dac_dirty) {
		for (x = 0; x < 256; x++) {
			c[x].r = (dac[x * 3] << 2) | (dac[x * 3] >> 4);
			c[x].g = (dac[x * 3 + 1] << 2) | (dac[x * 3 + 1] >> 4);
			c[x].b = (dac[x * 3 + 2] << 2) | (dac[x * 3 + 2] >> 4);
		}
		/* the same colours on both make SDL's blit a plain copy */
		SDL_SetColors(screen, c, 0, 256);
		if (shadow)
			SDL_SetColors(shadow, c, 0, 256);
		dac_dirty = 0;
	}

	if (paged) {
		if (SDL_MUSTLOCK(screen) && SDL_LockSurface(screen) < 0)
			return;
		copy_page();
#ifdef DEBUG
		if (dump_dir)
			video_dump(screen);
#endif
		if (SDL_MUSTLOCK(screen))
			SDL_UnlockSurface(screen);
	} else {
#ifdef DEBUG
		if (dump_dir)
			video_dump(shadow ? shadow : screen);
#endif
		if (shadow)
			SDL_BlitSurface(shadow, NULL, screen, NULL);
	}
	SDL_Flip(screen);
}

/* For loops that wait for input */
void gr_show_screen_paced(void)
{
	if (screen && !shown_this_period())
		gr_show_screen();
}

/* Shows the screen and waits for the display */
void gr_sync_display()
{
	gr_show_screen();
	wait_period();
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

/* Does SDL offer a w x h display mode with 8 bits? */
static int mode_offered(int w, int h, Uint32 flags)
{
	SDL_PixelFormat format;
	SDL_Rect **modes;

	memset(&format, 0, sizeof(format));
	format.BitsPerPixel = 8;
	format.BytesPerPixel = 1;
	modes = SDL_ListModes(&format, flags);
	if (modes == (SDL_Rect **)-1)
		return 1;
	for (; modes && *modes; modes++)
		if ((*modes)->w == w && (*modes)->h == h)
			return 1;
	return 0;
}

/* 320x100 is shown with doubled lines, 320x400 with doubled columns unless there is a fullscreen 320x400 mode */
static void set_window(int w, int h)
{
	Uint32 flags = SDL_HWSURFACE | VIDEO_BUFFERING | SDL_HWPALETTE | (screen ? screen->flags & SDL_FULLSCREEN : 0);
	int sw = w, need_shadow;

	paged = w != 320 || h != 200;
	if (h == 100)
		h = 200;
	if (w == 320 && h == 400 && !((flags & SDL_FULLSCREEN) && mode_offered(w, h, flags)))
		sw = 2 * w;
	if (!screen || screen->w != sw || screen->h != h) {
		if (shadow)
			SDL_FreeSurface(shadow);
		shadow = NULL;
		screen = SDL_SetVideoMode(sw, h, 8, flags);
		if (!screen)
			Error("SDL_SetVideoMode: %s", SDL_GetError());
		SDL_WM_SetCaption("Descent", "Descent");
		dac_dirty = 1;
	}
	note_flip_waits();

	need_shadow = !paged && ((screen->flags & SDL_HWSURFACE) || SDL_MUSTLOCK(screen) || screen->pitch != w);
#ifdef DEBUG
	need_shadow |= !paged && force_shadow;
#endif
	if (need_shadow && !shadow) {
		shadow = SDL_CreateRGBSurfaceFrom(video_memory, w, h, 8, w, 0, 0, 0, 0);
		if (!shadow)
			Error("SDL_CreateRGBSurfaceFrom: %s", SDL_GetError());
		dac_dirty = 1;
	} else if (!need_shadow && shadow) {
		SDL_FreeSurface(shadow);
		shadow = NULL;
	}
}

int gr_set_mode(int mode)
{
	grs_bitmap *bm;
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
	bm = &grd_curscreen->sc_canvas.cv_bitmap;
	bm->bm_x = 0;
	bm->bm_y = 0;
	bm->bm_w = w;
	bm->bm_h = h;
	bm->bm_type = BM_LINEAR;
	if (paged || shadow) {
		bm->bm_rowsize = w;
		bm->bm_data = video_memory;
	} else {
		bm->bm_rowsize = screen->pitch;
		bm->bm_data = screen->pixels;
		memset(screen->pixels, 0, screen->pitch * h);
	}
	gr_set_current_canvas(NULL);
	return 0;
}

int gr_close()
{
	if (gr_installed) {
		gr_installed = 0;
		free(grd_curscreen);
		grd_curscreen = NULL;
		if (shadow)
			SDL_FreeSurface(shadow);
		shadow = NULL;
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
	force_shadow = getenv("UD1_SHADOW") != NULL;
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

/* Selects the page shown at x, y in the modes with pages */
void gr_modex_setstart(short x, short y, int wait_for_retrace)
{
	if (paged)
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
