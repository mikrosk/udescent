/* Video stub: draws into memory, shows nothing */

#include "types.h"
#include "fix.h"
#include "gr.h"
#include "grdef.h"
#include "palette.h"
#include "dpmi.h"
#include "error.h"

/* Enough for two 320x400 pages, as VGA memory holds in mode X */
#define VIDEO_MEMORY_SIZE	(320 * 820)

static ubyte video_memory[VIDEO_MEMORY_SIZE];
unsigned char *gr_video_memory = video_memory;

int gr_installed = 0;

int gr_check_mode(int mode)
{
	return mode == SM_320x200C ? 0 : 11;
}

int gr_set_mode(int mode)
{
	if (mode == SM_ORIGINAL)
		return 0;
	if (mode != SM_320x200C)
		return 11;

	memset(grd_curscreen, 0, sizeof(grs_screen));
	grd_curscreen->sc_mode = mode;
	grd_curscreen->sc_w = 320;
	grd_curscreen->sc_h = 200;
	grd_curscreen->sc_aspect = fixdiv(grd_curscreen->sc_w * 3, grd_curscreen->sc_h * 4);
	grd_curscreen->sc_canvas.cv_bitmap.bm_w = 320;
	grd_curscreen->sc_canvas.cv_bitmap.bm_h = 200;
	grd_curscreen->sc_canvas.cv_bitmap.bm_rowsize = 320;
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
	}
	return 0;
}

int gr_init(int mode)
{
	int retcode;

	if (gr_installed)
		return 1;

	grd_curscreen = (grs_screen *)malloc(sizeof(grs_screen));
	memset(grd_curscreen, 0, sizeof(grs_screen));

	if ((retcode = gr_set_mode(mode)) != 0)
		return retcode;

	gr_set_current_canvas(&grd_curscreen->sc_canvas);

	if (!dpmi_allocate_selector( &gr_fade_table, 256*GR_FADE_LEVELS, &gr_fade_table_selector ))
		Error( "Error allocating fade table selector!" );

	if (!dpmi_allocate_selector( &gr_palette, 256*3, &gr_palette_selector ))
		Error( "Error allocating palette selector!" );

	gr_installed = 1;
	atexit((void (*)(void))gr_close);
	return 0;
}

void gr_sync_display()
{
}

unsigned outp(unsigned port, unsigned value)
{
	(void)port;
	return value;
}

unsigned inp(unsigned port)
{
	(void)port;
	return 0;
}

void gr_modex_setplane(short plane)
{
	(void)plane;
}

void gr_modex_setstart(short x, short y, int wait_for_retrace)
{
	(void)x; (void)y; (void)wait_for_retrace;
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
