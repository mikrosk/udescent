/* SDL start-up and event dispatch */

#include "sdlarch.h"
#include "error.h"

void (*sdl_event_hook[SDL_NUMEVENTS])(SDL_Event *ev);

void sdl_init_subsystem(Uint32 flags)
{
	static int initialised = 0;

	if (!initialised) {
		if (SDL_Init(0) < 0)
			Error("SDL_Init: %s", SDL_GetError());
		atexit(SDL_Quit);
		initialised = 1;
	}
	if (SDL_WasInit(flags) != flags && SDL_InitSubSystem(flags) < 0)
		Error("SDL_InitSubSystem: %s", SDL_GetError());
}

void sdl_pump_events(void)
{
	SDL_Event ev;

	if (!SDL_WasInit(SDL_INIT_VIDEO))
		return;
	while (SDL_PollEvent(&ev)) {
		if ((ev.type == SDL_KEYDOWN || ev.type == SDL_KEYUP) &&
		    ev.key.keysym.sym == SDLK_RETURN && (ev.key.keysym.mod & KMOD_ALT)) {
			if (ev.type == SDL_KEYDOWN)
				SDL_WM_ToggleFullScreen(SDL_GetVideoSurface());
		} else if (sdl_event_hook[ev.type])
			sdl_event_hook[ev.type](&ev);
		else if (ev.type == SDL_QUIT)
			exit(0);
	}
	video_update();
}
