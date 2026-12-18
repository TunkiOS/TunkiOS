#!/bin/sh
# Usage: [TARGET=<flake attribute>] scripts/build.sh <config> <build directory> [nix build arguments]
# TARGET defaults to the config's IMAGE.
set -eu
. "$1"
src=$2/base
shift 2
exec nix build "path:$src#${TARGET:-$IMAGE}" -o "$src/../result" "$@"
