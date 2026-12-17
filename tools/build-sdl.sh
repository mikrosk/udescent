#!/bin/sh
# Downloads and builds 32-bit SDL 1.2, SDL_mixer 1.2 and FluidSynth into tools/build/sdl.
# Needs g++-multilib, cmake, libx11-dev:i386, libxext-dev:i386 and libasound2-dev:i386.
set -e
tools=$(cd "$(dirname "$0")" && pwd)
build=$tools/build
prefix=$build/sdl
src=$build/sdl-src

# fetch <repository> <owner> <commit>
fetch() {
	[ -d "$1" ] || git clone "https://github.com/$2/$1" "$1"
	git -C "$1" cat-file -e "$3^{commit}" 2>/dev/null || git -C "$1" fetch origin
	git -C "$1" checkout -qf "$3"
}

mkdir -p "$src"
cd "$src"
fetch SDL-1.2 libsdl-org a04fd88d2343829511310931ed00ab54b16a34d1
fetch SDL_mixer libsdl-org f80faaf047ed51e61f9727b7dcc19048f94743d5	# branch SDL-1.2
fetch fluidsynth FluidSynth 3ede3f7c8ffc5d16e5d28f416cbfd71f3ad2b814	# 2.5.7
git -C fluidsynth submodule update --init gcem
git -C SDL_mixer apply "$tools/SDL_mixer-loop.patch"	# no pause when a song starts again

CC="gcc -m32"
CXX="g++ -m32"
export CC CXX
rm -rf build-sdl build-mixer build-fluidsynth

# the C++11 variant does not need a 32-bit glib
cmake -S fluidsynth -B build-fluidsynth -DCMAKE_BUILD_TYPE=Release \
	-DCMAKE_INSTALL_PREFIX="$prefix" -DCMAKE_INSTALL_LIBDIR=lib -Dosal=cpp11 \
	-Denable-alsa=off -Denable-aufile=off -Denable-dbus=off -Denable-ipv6=off -Denable-jack=off \
	-Denable-ladspa=off -Denable-libinstpatch=off -Denable-libsndfile=off -Denable-midishare=off \
	-Denable-native-dls=off -Denable-network=off -Denable-openmp=off -Denable-oss=off \
	-Denable-pipewire=off -Denable-pulseaudio=off -Denable-readline=off -Denable-sdl3=off \
	-Denable-systemd=off -Denable-threads=off
cmake --build build-fluidsynth -j8
cmake --install build-fluidsynth

PKG_CONFIG_LIBDIR=$prefix/lib/pkgconfig:/usr/lib/i386-linux-gnu/pkgconfig
CFLAGS="-O2 -fcommon -fno-strict-aliasing"
export PKG_CONFIG_LIBDIR CFLAGS
host="--build=i686-linux-gnu --host=i686-linux-gnu"

mkdir build-sdl build-mixer
cd build-sdl
../SDL-1.2/configure --prefix="$prefix" $host \
	--disable-video-x11-xrandr --disable-video-x11-vm --disable-video-x11-xinerama --disable-video-x11-xv \
	--disable-video-x11-dgamouse --disable-video-x11-xme --disable-video-directfb --disable-video-fbcon \
	--disable-video-svga --disable-video-opengl --disable-input-tslib \
	--disable-pulseaudio --disable-esd --disable-arts --disable-nas --disable-alsa-shared
make -j8 && make install

cd ../build-mixer
../SDL_mixer/configure --prefix="$prefix" $host --with-sdl-prefix="$prefix" --disable-sdltest \
	--disable-music-cmd --disable-music-mod --disable-music-ogg --disable-music-flac --disable-music-mp3 \
	--enable-music-fluidsynth-midi --disable-music-fluidsynth-shared --enable-music-timidity-midi \
	LDFLAGS="-Wl,-rpath,$prefix/lib"
make -j8 && make install
