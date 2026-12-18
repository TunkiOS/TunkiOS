#!/bin/sh
# Fetches the base tree at its pinned revision, applies patches/base/*.patch
# in order, and copies external/tunki and the frameworks tree into it.
# Usage: scripts/prepare.sh <config> <build directory>
set -eu
here=$(cd "$(dirname "$0")/.." && pwd)
. "$1"
out=$2
src=$out/base
mkdir -p "$out"
if [ ! -d "$src/.git" ]; then
    git clone --recurse-submodules "$BASE_URL" "$src"
fi
git -C "$src" fetch --quiet origin
git -C "$src" checkout --quiet --force "$BASE_REV"
git -C "$src" clean -fdxq
git -C "$src" submodule update --init --recursive --quiet
for p in "$here"/patches/base/*.patch; do
    echo "patch: $(basename "$p")"
    git -C "$src" apply "$p"
done
rm -rf "$src/tunki"
cp -R "$here/external/tunki" "$src/tunki"
if [ ! -d "$out/frameworks/.git" ]; then
    git clone "$FRAMEWORKS_URL" "$out/frameworks"
fi
git -C "$out/frameworks" fetch --quiet origin
git -C "$out/frameworks" checkout --quiet "$FRAMEWORKS_REV"
mkdir -p "$src/tunki/frameworks"
git -C "$out/frameworks" archive HEAD | tar -x -C "$src/tunki/frameworks"
# Nix only sees files git tracks
git -C "$src" add -A
