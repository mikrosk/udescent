# udescent: Descent 1
#
#   make                 needs gcc -m32; builds JWasm on first use
#   make DEBUG=1         -O0 -g, frame dumps with UD1_DUMP=dir [UD1_DUMP_EVERY=n]
#   make SANITIZE=1      ASAN + UBSAN (implies DEBUG=1)
#   make SDL_CONFIG=...  sdl-config of a 32-bit SDL 1.2 (tools/build-sdl.sh makes one)

JWASM      ?= ../tools/build/jwasm/build/GccUnixR/jwasm
OBJCOPY    ?= objcopy
SDL_CONFIG ?= $(firstword $(wildcard ../tools/build/sdl/bin/sdl-config) sdl-config)
DEBUG      ?= 0
SANITIZE   ?= 0

ifeq ($(origin CC),default)
CC := gcc -m32
endif

OBJDIR := obj

TARGET := udescent

INCDIRS := arch/dos lib includes 2d 3d bios cfile div fix iff mem misc \
           texmap vecmat main pslib ui

DEFS := -DNETWORK -DRELEASE -DNDEBUG

ifeq ($(SANITIZE),1)
DEBUG := 1
SANFLAGS := -fsanitize=address,undefined -fno-omit-frame-pointer
endif

ifeq ($(DEBUG),1)
OPT := -O0 -g
DEFS += -DDEBUG
else
OPT := -O2
endif

CFLAGS := -std=gnu89 -funsigned-char -fno-strict-aliasing -fwrapv \
          -Wall -Wno-unused-result -Wno-multichar -Wno-unknown-pragmas -Wno-pragmas \
          -Wno-comment -Wno-unused-variable $(OPT) $(SANFLAGS) $(DEFS) \
          $(addprefix -I,$(INCDIRS)) -include arch/dos/watcom.h
LDFLAGS := $(SANFLAGS)
LIBS     = $(shell $(SDL_CONFIG) --libs) -lSDL_mixer -lm
SDL_CFLAGS = $(shell $(SDL_CONFIG) --cflags)

GAME_SRCS := \
	main/inferno.c main/game.c main/gauges.c main/mglobal.c main/scores.c \
	main/object.c main/laser.c main/physics.c main/bm.c main/menu.c \
	main/gamesave.c main/switch.c main/effects.c main/texmerge.c \
	main/polyobj.c main/gamemine.c main/fireball.c main/ai.c main/aipath.c \
	main/hostage.c main/powerup.c main/fuelcen.c main/render.c main/hash.c \
	main/piggy.c main/args.c main/gameseg.c main/wall.c main/collide.c \
	main/lighting.c main/robot.c main/morph.c main/vclip.c main/weapon.c \
	main/fvi.c main/newdemo.c main/titles.c main/vfx.c main/gameseq.c \
	main/controls.c main/automap.c main/text.c main/network.c \
	main/newmenu.c main/netmisc.c main/victor.c main/gamefont.c \
	main/joydefs.c main/hud.c main/playsave.c main/endlevel.c \
	main/terrain.c main/kconfig.c main/modem.c main/multi.c \
	main/cntrlcen.c main/credits.c main/config.c main/kmatrix.c \
	main/paging.c main/mission.c main/iglasses.c main/songs.c \
	main/bmread.c main/state.c main/multibot.c main/nocomlib.c \
	main/slew.c main/dumpmine.c

LIB_SRCS := \
	2d/canvas.c 2d/bitmap.c 2d/font.c 2d/bitblt.c 2d/scanline.c 2d/pixel.c \
	2d/poly.c 2d/disc.c 2d/rect.c 2d/box.c 2d/gpixel.c 2d/palette.c \
	2d/line.c 2d/scale.c 2d/circle.c 2d/ibitblt.c 2d/rle.c 2d/pcx.c \
	cfile/cfile.c iff/iff.c mem/mem.c misc/error.c misc/parsarg.c \
	texmap/ntmap.c texmap/tmapflat.c

PLATFORM_SRCS := \
	arch/dos/dos.c arch/x86/x86.c \
	arch/sdl/main.c arch/sdl/video.c arch/sdl/key.c arch/sdl/mouse.c arch/sdl/joy.c \
	arch/sdl/timer.c arch/sdl/digi.c arch/sdl/midi.c arch/sdl/net.c

ASM_SRCS := \
	2d/linear.asm 2d/lbitblt.asm 2d/scalea.asm \
	3d/globvars.asm 3d/setup.asm 3d/matrix.asm 3d/points.asm 3d/draw.asm \
	3d/clipper.asm 3d/instance.asm 3d/rod.asm 3d/interp.asm \
	fix/fix.asm vecmat/vecmat.asm \
	texmap/tmap_per.asm texmap/tmap_lin.asm texmap/tmap_ll.asm \
	texmap/tmap_flt.asm texmap/tmapfade.asm \
	arch/x86/glue.asm arch/x86/inline.asm

# the assembly has absolute relocations in .text and no .note.GNU-stack
LDFLAGS += -no-pie -Wl,-z,noexecstack

SRCS := $(GAME_SRCS) $(LIB_SRCS) $(PLATFORM_SRCS)
OBJS := $(addprefix $(OBJDIR)/,$(SRCS:.c=.o) $(ASM_SRCS:.asm=.o))

# JWasm takes extra options from an environment variable of the same name
unexport JWASM
JWASMFLAGS := -q -elf -Zm -DNETWORK -DRELEASE -DNDEBUG \
              $(addprefix -I,$(INCDIRS)) -I$(OBJDIR)/inc
ASM_OBJS   := $(addprefix $(OBJDIR)/,$(ASM_SRCS:.asm=.o))
GLUE_OBJS  := $(filter $(OBJDIR)/arch/x86/%,$(ASM_OBJS))

$(TARGET): $(OBJS)
	$(CC) $(LDFLAGS) -o $@ $(OBJS) $(LIBS)

$(OBJDIR)/%.o: %.c
	@mkdir -p $(@D)
	$(CC) $(CFLAGS) -MMD -MP -c $< -o $@

$(OBJDIR)/arch/sdl/%.o: CFLAGS += $(SDL_CFLAGS)

$(GLUE_OBJS): $(OBJDIR)/%.o: %.asm
	@mkdir -p $(@D)
	$(JWASM) $(JWASMFLAGS) -Fo$@ $<

$(filter-out $(GLUE_OBJS),$(ASM_OBJS)): $(OBJDIR)/%.o: %.asm
	@mkdir -p $(@D)
	$(JWASM) $(JWASMFLAGS) -Fo$@ $<
	$(OBJCOPY) --redefine-syms=arch/x86/asmnames $@

$(ASM_OBJS): arch/x86/asmnames texmap/tmap_inc.asm $(wildcard $(addsuffix /*.inc,$(INCDIRS))) \
             | $(OBJDIR)/inc/VGAREGS.INC $(filter ../tools/%,$(JWASM))

# linear.asm includes it by this name
$(OBJDIR)/inc/VGAREGS.INC: 2d/vgaregs.inc
	@mkdir -p $(@D)
	ln -sf $(CURDIR)/$< $@

../tools/build/jwasm/build/GccUnixR/jwasm:
	../tools/jwasm/build.sh

clean:
	rm -rf obj $(TARGET)

.PHONY: clean
.DELETE_ON_ERROR:

-include $(OBJS:.o=.d)
