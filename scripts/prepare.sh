#!/bin/sh
# Fetches the base tree at the revision the external/darwin submodule pins,
# and copies external/tunki, the frameworks tree and optional daemon sources into it.
# Usage: scripts/prepare.sh <config> <build directory>
set -eu
here=$(cd "$(dirname "$0")/.." && pwd)
. "$1"
out=$2
src=$out/base
# The base tree is the submodule: its URL, and the revision the index records,
# so that a staged bump is built before it is committed.
BASE_URL=$(git -C "$here" config -f .gitmodules submodule.external/darwin.url)
BASE_REV=$(git -C "$here" ls-files --stage external/darwin | cut -d' ' -f2)
mkdir -p "$out"
if [ ! -d "$src/.git" ]; then
    git clone --recurse-submodules "$BASE_URL" "$src"
fi
git -C "$src" remote set-url origin "$BASE_URL"
git -C "$src" fetch --quiet origin
# a checked-out submodule may hold commits not pushed yet
if [ -e "$here/external/darwin/.git" ]; then
    git -C "$src" fetch --quiet "$here/external/darwin" "$BASE_REV" || true
fi
git -C "$src" checkout --quiet --force "$BASE_REV"
git -C "$src" clean -fdxq
git -C "$src" submodule update --init --recursive --quiet
rm -rf "$src/tunki"
cp -R "$here/external/tunki" "$src/tunki"
if [ ! -d "$out/frameworks/.git" ]; then
    git clone "$FRAMEWORKS_URL" "$out/frameworks"
fi
git -C "$out/frameworks" fetch --quiet origin "$FRAMEWORKS_REV"
git -C "$out/frameworks" checkout --quiet --force FETCH_HEAD
mkdir -p "$src/tunki/frameworks"
git -C "$out/frameworks" archive HEAD | tar -x -C "$src/tunki/frameworks"
if [ -n "${DAEMONS_REV:-}" ]; then
    if [ ! -d "$out/daemons/.git" ]; then
        git clone "$DAEMONS_URL" "$out/daemons"
    fi
    git -C "$out/daemons" fetch --quiet origin "$DAEMONS_REV"
    mkdir -p "$src/tunki/daemons"
    git -C "$out/daemons" archive "$DAEMONS_REV" | tar -x -C "$src/tunki/daemons"
    python3 "$here/scripts/vendor-daemon-dependencies.py" \
        "$src/tunki/daemons/bluetoothd/Package.resolved" "$out/daemon-dependencies" "$src/tunki/daemons/vendor"
    git -C "$src" add -f tunki/daemons
fi
if [ -n "${PLATFORM_REV:-}" ]; then
    if [ ! -d "$out/platform/.git" ]; then
        git clone "$PLATFORM_URL" "$out/platform"
    fi
    git -C "$out/platform" fetch --quiet origin "$PLATFORM_REV"
    mkdir -p "$src/tunki/platform"
    git -C "$out/platform" archive "$PLATFORM_REV" | tar -x -C "$src/tunki/platform"
    git -C "$src" add -f tunki/platform
fi
# Nix only sees files git tracks
git -C "$src" add -A
