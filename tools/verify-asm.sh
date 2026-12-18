#!/bin/sh
# Assembles the ud1 assembly modules with the patched JWasm (OMF and ELF) and compares them with
# your own copy of DESCENTR.EXE v1.5 (registered, Jan 5 1996) and with each other.
# The modules in $fixed carry fixes of assembly bugs (BUGS.md) and are expected to differ from the exe.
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

modules="2d/lbitblt 2d/linear 2d/scalea 3d/clipper 3d/draw 3d/globvars
3d/instance 3d/interp 3d/matrix 3d/points 3d/rod 3d/setup fix/fix
texmap/tmap_per texmap/tmap_lin texmap/tmap_ll texmap/tmap_flt texmap/tmapfade
vecmat/vecmat"
fixed="clipper draw instance interp linear points rod tmap_lin tmap_ll tmap_per tmapfade vecmat"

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
	case " $fixed " in *" $n "*) ;; *) names="$names $n" ;; esac
	cd "$src/${m%/*}"
	"$jwasm" $flags -omf -Fo"$out/$n.obj" -Fw"$out/$n.omf.err" "$n.asm" > "$out/$n.omf.log" 2>&1 ||
		echo "$m OMF: $(grep -m1 -i error "$out/$n.omf.log")"
	"$jwasm" $flags -elf -Fo"$out/$n.o" -Fw"$out/$n.elf.err" "$n.asm" > "$out/$n.elf.log" 2>&1 ||
		{ rm -f "$out/$n.o"; echo "$m ELF: $(grep -m1 -i error "$out/$n.elf.log")"; }
done
status=0
python3 "$tools/asmcmp.py" "$1" "$out" $names || status=1
echo "intended differences:"
for n in $fixed; do
	if python3 "$tools/asmcmp.py" "$1" "$out" "$n" > "$out/$n.cmp"; then
		echo "$n: expected to differ from the exe, but does not"
		status=1
	fi
	sed 1d "$out/$n.cmp"
	if grep -q -e ' differ$' -e 'not assembled' "$out/$n.cmp"; then
		status=1
	fi
done
exit $status
