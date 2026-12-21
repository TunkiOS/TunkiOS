#!/bin/sh
# Fetches the base tree at the revision the darwin submodule pins, and copies
# external/tunki, the frameworks tree and, where the config asks, the daemon
# and platform sources into it, each at the revision its submodule pins.
# Usage: scripts/prepare.sh <config> <build directory>
set -eu
here=$(cd "$(dirname "$0")/.." && pwd)
. "$1"
out=$2
src=$out/base

# A submodule's URL, and the revision the index records, so that a staged
# bump is built before it is committed.
url() { git -C "$here" config -f .gitmodules "submodule.$1.url"; }
rev() { git -C "$here" ls-files --stage "$1" | cut -d' ' -f2; }

# Clones submodule $1 into $out/$1 once, and fetches its pinned revision,
# from a checked-out submodule first, as it may hold commits not pushed yet.
fetch() {
    [ -d "$out/$1/.git" ] || git clone --quiet "$(url "$1")" "$out/$1"
    git -C "$out/$1" remote set-url origin "$(url "$1")"
    if [ -e "$here/$1/.git" ]; then
        git -C "$out/$1" fetch --quiet "$here/$1" "$(rev "$1")" || true
    fi
    git -C "$out/$1" cat-file -e "$(rev "$1")^{commit}" 2>/dev/null ||
        git -C "$out/$1" fetch --quiet origin "$(rev "$1")"
}

# Copies submodule $1 at its pinned revision into tunki/$1 of the base tree.
copy() {
    fetch "$1"
    mkdir -p "$src/tunki/$1"
    git -C "$out/$1" archive "$(rev "$1")" | tar -x -C "$src/tunki/$1"
}

mkdir -p "$out"
if [ ! -d "$src/.git" ]; then
    git clone --quiet "$(url darwin)" "$src"
fi
git -C "$src" remote set-url origin "$(url darwin)"
git -C "$src" fetch --quiet origin
if [ -e "$here/darwin/.git" ]; then
    git -C "$src" fetch --quiet "$here/darwin" "$(rev darwin)" || true
fi
git -C "$src" checkout --quiet --force "$(rev darwin)"
git -C "$src" clean -fdxq
git -C "$src" submodule update --init --recursive --quiet

rm -rf "$src/tunki"
cp -R "$here/external/tunki" "$src/tunki"
copy frameworks
if [ "${WITH_DAEMONS:-no}" = yes ]; then
    copy daemons
    python3 "$here/scripts/vendor-daemon-dependencies.py" \
        "$src/tunki/daemons/bluetoothd/Package.resolved" "$out/daemon-dependencies" "$src/tunki/daemons/vendor"
    git -C "$src" add -f tunki/daemons
fi
if [ "${WITH_PLATFORM:-no}" = yes ]; then
    copy platform
    git -C "$src" add -f tunki/platform
fi
# Nix only sees files git tracks
git -C "$src" add -A
