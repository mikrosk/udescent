# udescent: Descent 1
#
#   make                 Atari, 68020 to 68060 with FPU
#   make DEBUG=1         -O0 -g, frame dumps with UD1_DUMP=dir [UD1_DUMP_EVERY=n]
#   make CC=...          compiler, m68k-atari-mintelf-gcc if not given
#   make SDL_CONFIG=...  sdl-config of SDL 1.2, from the sys-root of the compiler if not given

DEBUG      ?= 0

OBJDIR := obj

TARGET := udescent.prg

CPUFLAGS := -m68020-60 -mtune=68060 -mfastcall -fomit-frame-pointer

ifeq ($(origin CC),default)
CC := m68k-atari-mintelf-gcc
endif

SDL_CONFIG ?= $(shell $(CC) -print-sysroot)/usr/bin/$(shell $(CC) $(CPUFLAGS) -print-multi-directory)/sdl-config

INCDIRS := arch/dos lib includes 2d 3d bios cfile div fix iff mem misc \
           texmap vecmat main pslib

DEFS := -DNETWORK -DRELEASE -DNDEBUG

ifeq ($(DEBUG),1)
OPT := -O0 -g
DEFS += -DDEBUG
else
OPT := -O2
endif

CFLAGS := $(CPUFLAGS) -std=gnu89 -funsigned-char -fno-strict-aliasing -fwrapv \
          -Wall -Wno-unused-result -Wno-multichar -Wno-unknown-pragmas -Wno-pragmas \
          -Wno-comment -Wno-unused-variable -Werror=implicit-function-declaration $(OPT) $(DEFS) \
          $(addprefix -I,$(INCDIRS)) -include arch/dos/watcom.h
LDFLAGS := $(CPUFLAGS) -Wl,--stack,512k
LIBS     = -lSDL_mixer $(shell $(SDL_CONFIG) --libs) -lm
SDL_CFLAGS = $(shell $(SDL_CONFIG) --cflags)

GAME_SRCS := \
	main/inferno.c main/game.c main/gauges.c main/mglobal.c main/scores.c \
	main/object.c main/laser.c main/physics.c main/bm.c main/menu.c \
	main/gamesave.c main/switch.c main/effects.c main/texmerge.c \
	main/polyobj.c main/gamemine.c main/fireball.c main/ai.c main/aipath.c \
	main/hostage.c main/powerup.c main/fuelcen.c main/render.c main/hash.c \
	main/piggy.c main/args.c main/gameseg.c main/wall.c main/collide.c \
	main/lighting.c main/robot.c main/morph.c main/vclip.c main/weapon.c \
	main/fvi.c main/newdemo.c main/titles.c main/gameseq.c \
	main/controls.c main/automap.c main/text.c main/network.c \
	main/newmenu.c main/netmisc.c main/gamefont.c \
	main/joydefs.c main/hud.c main/playsave.c main/endlevel.c \
	main/terrain.c main/kconfig.c main/modem.c main/multi.c \
	main/cntrlcen.c main/credits.c main/config.c main/kmatrix.c \
	main/paging.c main/mission.c main/songs.c \
	main/state.c main/multibot.c main/nocomlib.c main/slew.c

LIB_SRCS := \
	2d/canvas.c 2d/bitmap.c 2d/font.c 2d/bitblt.c 2d/scanline.c 2d/pixel.c \
	2d/poly.c 2d/disc.c 2d/rect.c 2d/box.c 2d/gpixel.c 2d/palette.c \
	2d/line.c 2d/scale.c 2d/circle.c 2d/ibitblt.c 2d/rle.c 2d/pcx.c \
	cfile/cfile.c iff/iff.c mem/mem.c misc/error.c misc/parsarg.c \
	texmap/ntmap.c texmap/tmapflat.c

PLATFORM_SRCS := \
	arch/dos/dos.c \
	arch/sdl/main.c arch/sdl/video.c arch/sdl/key.c arch/sdl/mouse.c arch/sdl/joy.c \
	arch/sdl/timer.c arch/sdl/digi.c arch/sdl/midi.c arch/sdl/net.c

ASM_SRCS := \
	2d/linear.S 2d/lbitblt.S 2d/scalea.S 2d/inline_m68k.S \
	3d/globvars.S 3d/setup.S 3d/matrix.S 3d/points.S 3d/draw.S \
	3d/clipper.S 3d/instance.S 3d/rod.S 3d/interp.S \
	fix/fix.S vecmat/vecmat.S \
	texmap/tmap_per.S texmap/tmap_lin.S texmap/tmap_ll.S \
	texmap/tmap_flt.S texmap/tmapfade.S

SRCS := $(GAME_SRCS) $(LIB_SRCS) $(PLATFORM_SRCS)
ASM_OBJS := $(patsubst %,$(OBJDIR)/%.o,$(basename $(ASM_SRCS)))
OBJS := $(addprefix $(OBJDIR)/,$(SRCS:.c=.o)) $(ASM_OBJS)

$(TARGET): $(OBJS)
	$(CC) $(LDFLAGS) -o $@ $(OBJS) $(LIBS)

$(OBJDIR)/%.o: %.c
	@mkdir -p $(@D)
	$(CC) $(CFLAGS) -MMD -MP -c $< -o $@

$(OBJDIR)/arch/sdl/%.o: CFLAGS += $(SDL_CFLAGS)

$(OBJDIR)/%.o: %.S $(wildcard $(addsuffix /*.inc,$(INCDIRS)))
	@mkdir -p $(@D)
	$(CC) $(CPUFLAGS) $(DEFS) $(addprefix -I,$(INCDIRS)) -MMD -MP -c $< -o $@

clean:
	rm -rf obj $(TARGET)

.PHONY: clean
.DELETE_ON_ERROR:

-include $(OBJS:.o=.d)
