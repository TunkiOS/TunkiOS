#!/bin/sh
# Boots a built image headless in QEMU with the base's VM runner, and watches
# its serial console until the marker shows (success), the kernel panics, QEMU
# exits or the time runs out (failure). The console is kept in serial.log.
# Usage: scripts/boot-check.sh <config> <build directory> [seconds]
set -eu
. "$1"
out=$(cd "$2" && pwd)
src=$out/base
limit=${3:-900}
# A config can set BOOT_MARKER, an extended regular expression.
# By default, a login prompt, or the console banner an image that starts a shell on
# the console prints before its prompt
marker=${BOOT_MARKER:-'login:|Darwin/[^ ]+ \([^)]*\) \(console\)'}
log=$out/serial.log

image=
for candidate in "$out"/result/*.img; do
    [ -e "$candidate" ] && { image=$candidate; break; }
done
[ -n "$image" ] || { echo "boot-check: no image in $out/result" >&2; exit 1; }

# KVM where the runner has it, else QEMU's emulator
app=vm
[ -w /dev/kvm ] && app=kvm
echo "boot-check: $image with the $app runner, up to ${limit}s, waiting for /$marker/"

export PUREDARWIN_IMAGE="$image"
export PUREDARWIN_VM_DISPLAY=none
export PUREDARWIN_VM_STATE_DIR="$out/vm-state"
export PUREDARWIN_VM_SSH_PORT=${PUREDARWIN_VM_SSH_PORT:-22222}
rm -rf "$PUREDARWIN_VM_STATE_DIR"
: > "$log"
nix run "path:$src#$app" < /dev/null > "$log" 2>&1 &
pid=$!

stop() {
    kill "$pid" 2>/dev/null || true
    sleep 2
    kill -9 "$pid" 2>/dev/null || true
}
trap stop EXIT INT TERM

# The runner is an app, which nix run builds first, QEMU included: the time limit
# starts once QEMU runs, so that it counts the boot alone
build_limit=${BOOT_BUILD_LIMIT:-3600}
waited=0
# by process name: the runner starts it by name, so its command line need not hold a path
until pgrep 'qemu-system' > /dev/null; do
    if ! kill -0 "$pid" 2>/dev/null; then
        echo "boot-check: the runner exited before QEMU started" >&2
        tail -n 60 "$log"
        exit 1
    fi
    if [ "$waited" -ge "$build_limit" ]; then
        echo "boot-check: QEMU did not start after ${build_limit}s" >&2
        tail -n 60 "$log"
        exit 1
    fi
    sleep 5
    waited=$((waited + 5))
done
echo "boot-check: QEMU started after ${waited}s"

status=1
elapsed=0
while [ "$elapsed" -lt "$limit" ]; do
    if grep -Eq "$marker" "$log"; then
        echo "boot-check: booted in about ${elapsed}s"
        status=0
        break
    fi
    if grep -q 'panic(' "$log"; then
        echo "boot-check: the kernel panicked" >&2
        break
    fi
    if ! kill -0 "$pid" 2>/dev/null; then
        echo "boot-check: QEMU exited" >&2
        break
    fi
    sleep 5
    elapsed=$((elapsed + 5))
done
[ "$elapsed" -lt "$limit" ] || echo "boot-check: no marker after ${limit}s" >&2
echo "--- last lines of the serial console"
tail -n 60 "$log" | tr -d '\r'
exit "$status"
