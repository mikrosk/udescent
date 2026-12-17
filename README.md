# udescent

Descent 1 built from the original Parallax source, with the original assembly and a thin SDL 1.2 layer (32-bit Linux/x86).
Known bugs are in [BUGS.md](BUGS.md).

## Building

Debian, Ubuntu:

```
sudo apt install gcc-multilib libx11-dev:i386 libxext-dev:i386 libasound2-dev:i386 freepats git curl
```

Arch, Manjaro (the `lib32` packages need the multilib repository; for the music see [below](#music)):

```
sudo pacman -S --needed base-devel lib32-gcc-libs lib32-glibc lib32-libx11 lib32-libxext lib32-alsa-lib git curl
```

Then:

```
tools/build-sdl.sh
make -C ud1
```

The first build also downloads and builds JWasm. Run `ud1/udescent` from the directory with the game data.

## Music

The music is played with the instruments of Debian's `freepats` package, found through `/etc/timidity/freepats.cfg`. Without
them there are only sound effects. SoundFonts (`.sf2`, such as Arch's `freepats-general-midi`) do not work.

Where the package is not available, unpack it anywhere and set `TIMIDITY_CFG`:

```
mkdir freepats && cd freepats
curl -LO https://deb.debian.org/debian/pool/main/f/freepats/freepats_20060219-4_all.deb
bsdtar -xOf freepats_20060219-4_all.deb 'data.tar.*' | bsdtar -xf -
sed "s#^dir .*#dir $PWD/usr/share/midi/freepats#" etc/timidity/freepats.cfg > freepats.cfg
export TIMIDITY_CFG=$PWD/freepats.cfg
```

## Game data

The registered version 1.5 is needed: `descent.hog` and `descent.pig`, upper or lower case.

| File        | Size    | MD5                              |
|-------------|---------|----------------------------------|
| descent.hog | 6856701 | c792a21a30b869b1ec6d31ad64e9557e |
| descent.pig | 4920305 | fa7e48b7b1495399af838e31ac13b7da |

### Patching 1.0 or 1.4a to 1.5

Use these two patches, one after the other (`sudo apt install dosbox unrar p7zip-full` or
`sudo pacman -S --needed dosbox unrar 7zip`):

| Patch      | From | To   |
|------------|------|------|
| d1_14a.exe | 1.0  | 1.4a |
| d1_15.exe  | 1.4a | 1.5  |

They were on <https://web.archive.org/web/20090927050418/http://www.descent2.com:80/patches/d1/>. Do not use the direct
1.0 to 1.5 patch (DREG15.zip): it disables the music from level 8 on.

Each patch can run for some minutes; `cycles max` makes DOSBox as fast as it can be.

1. Copy the complete game into an empty directory. The patches change the programs as well as the data, so the hog and pig
   files alone are not enough. From a CD image:

   ```
   mkdir descent && cd descent
   7z e /path/to/descent.iso 'DESCENT/*'
   ```

2. Version 1.0 only: patch to 1.4a.

   ```
   unrar e -o+ /path/to/d1_14a.exe
   dosbox -c "cycles max" -c "mount c ." -c "c:" -c "patch" -c "pause" -c "exit"
   ```

3. Patch to 1.5.

   ```
   unrar e -o+ /path/to/d1_15.exe
   dosbox -c "cycles max" -c "mount c ." -c "c:" -c "patch" -c "pause" -c "exit"
   ```

4. Compare with the table above:

   ```
   md5sum descent.hog descent.pig DESCENT.HOG DESCENT.PIG 2>/dev/null
   ```

If a patch stops with "Old file not found", the programs are a different release. `patch -IGNOREMISSING` then still patches the
data files, which is all that is needed here. This is also worth trying with version 1.4, for which there is no patch of its own.
