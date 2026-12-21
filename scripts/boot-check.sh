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
marker=${BOOT_MARKER:-login:}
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
# Builds the runner and QEMU first, so the time limit counts the boot alone
nix build "path:$src#$app" --no-link
: > "$log"
nix run "path:$src#$app" < /dev/null > "$log" 2>&1 &
pid=$!

stop() {
    kill "$pid" 2>/dev/null || true
    sleep 2
    kill -9 "$pid" 2>/dev/null || true
}
trap stop EXIT INT TERM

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
