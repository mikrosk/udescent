/* Shared by the SDL platform modules */
#ifndef _SDLARCH_H
#define _SDLARCH_H

#pragma pack(push)
#pragma pack()
#include <SDL.h>
#pragma pack(pop)

/* Starts SDL on first use, then the given subsystems */
void sdl_init_subsystem(Uint32 flags);

/* Hands each pending event to sdl_event_hook[type] */
void sdl_pump_events(void);

/* Set by a module for the event types it handles; others are dropped */
extern void (*sdl_event_hook[SDL_NUMEVENTS])(SDL_Event *ev);

#endif
