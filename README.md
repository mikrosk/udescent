# udescent

Descent 1 for the Atari, built from the original Parallax source with its assembly translated to the 68020 and a thin SDL 1.2
layer. It needs a 68020, 68030, 68040 or 68060 with FPU. Known bugs are in [BUGS.md](BUGS.md).

The tag `x86-final` is the last version for the PC.

## Building

`m68k-atari-mintelf-gcc` with SDL 1.2 and SDL_mixer in its sys-root (the `m68020-60/mfastcall` variant) builds
`ud1/udescent.prg`:

```
make -C ud1
```

Run it from the directory with the game data. `-fps` shows the frame rate.

## Music

The music goes to the MIDI port. A file `<song>.wav` beside the game data replaces a song.

## Game data

The registered version 1.5 is needed: `descent.hog` and `descent.pig`, upper or lower case.

| File        | Size    | MD5                              |
|-------------|---------|----------------------------------|
| descent.hog | 6856701 | c792a21a30b869b1ec6d31ad64e9557e |
| descent.pig | 4920305 | fa7e48b7b1495399af838e31ac13b7da |

### Patching 1.0 or 1.4a to 1.5

Use these two patches on a PC, one after the other, with DOSBox, unrar and 7-Zip:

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
