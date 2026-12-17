#!/bin/sh
# Builds JWasm at a pinned commit with the patches in this directory.
# usage: tools/jwasm/build.sh [dir]    (default dir: tools/build/jwasm)
# The binary ends up in <dir>/build/GccUnixR/jwasm.
set -e
here=$(cd "$(dirname "$0")" && pwd)
dir=${1:-$here/../build/jwasm}
url=${JWASM_URL:-https://github.com/Baron-von-Riedesel/JWasm.git}

[ -d "$dir/.git" ] || git clone -q "$url" "$dir"
cd "$dir"
git checkout -q -f b2d4720
git apply "$here"/*.patch
make -s -f GccUnix.mak > build.log 2>&1 || { tail -20 build.log >&2; exit 1; }
echo "$dir/build/GccUnixR/jwasm"
