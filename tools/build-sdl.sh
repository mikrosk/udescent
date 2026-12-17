#!/bin/sh
# Downloads and builds 32-bit SDL 1.2 and SDL_mixer 1.2.12 into tools/build/sdl.
# Needs gcc-multilib, libx11-dev:i386, libxext-dev:i386 and libasound2-dev:i386.
set -e
build=$(cd "$(dirname "$0")" && pwd)/build
prefix=$build/sdl
src=$build/sdl-src
commit=a04fd88d2343829511310931ed00ab54b16a34d1
mixer=SDL_mixer-1.2.12
mixer_sha256=1644308279a975799049e4826af2cfc787cad2abb11aa14562e402521f86992a

mkdir -p "$src"
cd "$src"
[ -d SDL-1.2 ] || git clone https://github.com/libsdl-org/SDL-1.2 SDL-1.2
git -C SDL-1.2 checkout -q $commit
[ -f $mixer.tar.gz ] || curl -sSfLO https://www.libsdl.org/projects/SDL_mixer/release/$mixer.tar.gz
echo "$mixer_sha256  $mixer.tar.gz" | sha256sum -c
[ -d $mixer ] || tar xzf $mixer.tar.gz

PKG_CONFIG_LIBDIR=/usr/lib/i386-linux-gnu/pkgconfig
CC="gcc -m32"
CFLAGS="-O2 -fcommon -fno-strict-aliasing"
export PKG_CONFIG_LIBDIR CC CFLAGS
host="--build=i686-linux-gnu --host=i686-linux-gnu"

rm -rf build-sdl build-mixer
mkdir build-sdl build-mixer
cd build-sdl
../SDL-1.2/configure --prefix="$prefix" $host \
	--disable-video-x11-xrandr --disable-video-x11-vm --disable-video-x11-xinerama --disable-video-x11-xv \
	--disable-video-x11-dgamouse --disable-video-x11-xme --disable-video-directfb --disable-video-fbcon \
	--disable-video-svga --disable-video-opengl --disable-input-tslib \
	--disable-pulseaudio --disable-esd --disable-arts --disable-nas --disable-alsa-shared
make -j8 && make install

cd ../build-mixer
../$mixer/configure --prefix="$prefix" $host --with-sdl-prefix="$prefix" --disable-sdltest \
	--disable-music-cmd --disable-music-mod --disable-music-ogg --disable-music-flac --disable-music-mp3 \
	--disable-music-fluidsynth-midi --disable-music-timidity-midi
make -j8 && make install
