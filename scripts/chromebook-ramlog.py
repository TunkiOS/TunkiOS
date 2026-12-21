#!/usr/bin/env python3
# chromebook-ramlog.py - read the DRAM console of a one-shot boot from a Chromebook's second kernel slot,
# from the system in the first slot. Run as root.
# The loader and the kernel keep 8 copies of a ring in the firmware's ramoops region: u32 magic "PDRL",
# u32 head (bytes ever written), u32 data size, u32 boot count, then the ring. The system that boots next
# rewrites a few header bytes of copies 0 and 4, so each byte is the bitwise majority of the copies.
# ramoops holds the region, so it is unbound first; it binds again on the next boot.
import mmap, os, struct, sys

BASE = 0xffec7000  # the ramoops region on trogdor wormdingler (Lenovo IdeaPad Duet 3)
COPIES, COPY = 8, 0x10000
MAGIC = 0x4c524450

def unbind():
    d = '/sys/bus/platform/drivers/ramoops'
    for n in os.listdir(d) if os.path.isdir(d) else []:
        if os.path.islink(os.path.join(d, n)) and n != 'module':
            try:
                open(os.path.join(d, 'unbind'), 'w').write(n)
            except OSError as e:
                print('ramoops unbind %s: %s' % (n, e), file=sys.stderr)

def main():
    unbind()
    fd = os.open('/dev/mem', os.O_RDONLY | os.O_SYNC)
    # read() of this reserved RAM fails with EFAULT under the strict /dev/mem checks; mmap is allowed.
    m = mmap.mmap(fd, COPIES * COPY, mmap.MAP_SHARED, mmap.PROT_READ, offset=BASE)
    raw = bytes(m[:])
    m.close()
    os.close(fd)
    copies = [raw[i * COPY:(i + 1) * COPY] for i in range(COPIES)]
    # two CPUs that print at once each advance every copy's head, and a copy can miss one of their
    # bytes, so the copies' heads drift apart and a byte-by-byte vote mixes shifted text. Then the
    # copies whose header is intact and whose head is the most common are voted on, alone
    heads = {}
    for c in copies:
        m_, h_, s_, _ = struct.unpack_from('<4I', c)
        if m_ == MAGIC and s_ == COPY - 16:
            heads.setdefault(h_, []).append(c)
    if len(heads) > 1:
        best = max(heads.values(), key=len)
        print('copies disagree on the head (%s), using the %u that agree' %
              (', '.join(str(h) for h in sorted(heads)), len(best)), file=sys.stderr)
        copies = best
    out = bytearray(COPY)
    for b in range(COPY):
        v = 0
        for bit in range(8):
            if 2 * sum((c[b] >> bit) & 1 for c in copies) > len(copies):
                v |= 1 << bit
        out[b] = v
    magic, head, size, boots = struct.unpack_from('<4I', out)
    print('magic %08x head %u size %u boot %u' % (magic, head, size, boots), file=sys.stderr)
    if magic != MAGIC or size != COPY - 16:
        print('no PureDarwin log here', file=sys.stderr)
        return 1
    data = out[16:]
    if head <= size:
        text = data[:head]
    else:
        s = head % size
        text = data[s:] + data[:s]
    sys.stdout.write(text.decode('utf-8', 'replace'))
    return 0

sys.exit(main())
