#!/bin/sh
# Assembles the ud1 assembly modules with the patched JWasm (OMF and ELF) and compares them with
# your own copy of DESCENTR.EXE v1.5 (registered, Jan 5 1996) and with each other.
# usage: tools/verify-asm.sh <descentr.exe>
# env:   JWASM_BIN  assembler to use (default: built by tools/jwasm/build.sh)
set -e
[ -f "$1" ] || { echo "usage: $0 <descentr.exe>" >&2; exit 2; }
tools=$(cd "$(dirname "$0")" && pwd)
src=$tools/../ud1
out=$tools/build/asm
jwasm=${JWASM_BIN:-$tools/build/jwasm/build/GccUnixR/jwasm}
[ -x "$jwasm" ] || "$tools/jwasm/build.sh" >/dev/null
unset JWASM     # JWasm reads extra command line options from it

modules="2d/lbitblt 2d/linear 2d/modex 2d/scalea 2d/vesa 3d/clipper 3d/draw 3d/globvars
3d/instance 3d/interp 3d/matrix 3d/points 3d/rod 3d/setup bios/joy bios/timer div/div0 fix/fix
main/soscodec texmap/tmap_per texmap/tmap_lin texmap/tmap_ll texmap/tmap_flt texmap/tmapfade
vecmat/vecmat"

rm -rf "$out"
mkdir -p "$out/inc"
# the sources include some files by upper case names
find "$src" -name '*.inc' -o -name '*.asm' | while read -r f; do
	b=$(basename "$f")
	for n in "$b" "$(echo "$b" | tr a-z A-Z)" "$(echo "$b" | tr A-Z a-z)"; do
		ln -sf "$f" "$out/inc/$n"
	done
done

flags="-q -X -Zm -DNETWORK -DRELEASE -DNDEBUG -I$out/inc"
names=
for m in $modules; do
	n=${m#*/}
	[ -f "$src/$m.asm" ] || { echo "$m: missing" >&2; exit 1; }
	names="$names $n"
	cd "$src/${m%/*}"
	"$jwasm" $flags -omf -Fo"$out/$n.obj" -Fw"$out/$n.omf.err" "$n.asm" > "$out/$n.omf.log" 2>&1 ||
		echo "$m OMF: $(grep -m1 -i error "$out/$n.omf.log")"
	"$jwasm" $flags -elf -Fo"$out/$n.o" -Fw"$out/$n.elf.err" "$n.asm" > "$out/$n.elf.log" 2>&1 ||
		{ rm -f "$out/$n.o"; echo "$m ELF: $(grep -m1 -i error "$out/$n.elf.log")"; }
done
exec python3 "$tools/asmcmp.py" "$1" "$out" $names
