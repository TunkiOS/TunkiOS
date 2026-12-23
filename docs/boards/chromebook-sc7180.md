# SC7180 Chromebook (trogdor wormdingler)

The Lenovo IdeaPad Duet 3: a Qualcomm SC7180 tablet. It boots from a USB stick,
which holds both the kernel and the root filesystem. Nothing is written to the
internal disk, so the system installed there stays as it is, and the firmware's
menu chooses between the two at each start. The board has no serial port that can
be reached without a debug cable, so the console goes to DRAM. The internal
system reads it back after the board resets.

Status: the whole system boots. launchd and the base daemons start, and the
Adreno 618 runs both GL ES 3.2 (freedreno) and Vulkan 1.3 (turnip) from
userspace. The desktop image shows the Argon desktop on the internal panel, with
the keyboard cover, touchpad and touchscreen working. The bring-up log below says
what each run showed.

## Building

```sh
scripts/prepare.sh configs/arm64-lenovo-duet-3-image.conf output/arm64-chromebook-sc7180
scripts/build.sh configs/arm64-lenovo-duet-3-image.conf output/arm64-chromebook-sc7180
```

The result holds two files:

- `puredarwin-arm64-sc7180-wormdingler.img`: a 4.5 GB disk image, with a 256 MiB
  ESP the board does not use and a 4 GiB ext4 root with the UUID the kernel
  partition names.
- `puredarwin-sc7180-wormdingler-usb.kpart`: the kernel partition, signed with the
  developer keys. It finds its root by UUID, with `boot-uuid=`, and has
  `pdduetcheck=1` among its boot arguments.

This system runs the boot check described below and does not light the panel. For
the desktop, build the other target from the same tree:

```sh
TARGET=image-arm64-sc7180-wormdingler-desktop \
  scripts/build.sh configs/arm64-lenovo-duet-3-image.conf output/arm64-chromebook-sc7180
```

Its files are `puredarwin-arm64-sc7180-wormdingler-desktop.img` and
`puredarwin-sc7180-wormdingler-desktop.kpart`. It has no boot check, and stays up
until it is restarted.

## Preparing the USB stick

The disk image has no kernel partition, so it is added to the stick by hand. The
commands run as root, on the board's internal system or on any Linux machine with
`cgpt`. `/dev/sdX` is the stick. Check its name with `lsblk` first, because
writing the image erases the stick. The stick must hold at least 8 GB.

1. Write the image:

   ```sh
   dd if=puredarwin-arm64-sc7180-wormdingler.img of=/dev/sdX bs=4M conv=fsync
   ```

   Write the whole image, without `conv=sparse`. Blocks it skips keep whatever the
   stick held before, and the ext4 root needs them to be zero.

2. Move the backup partition table to the end of the stick, then add a 64 MiB
   ChromeOS kernel partition right after the image:

   ```sh
   cgpt repair /dev/sdX
   cgpt add -i 3 -b 8916992 -s 131072 -t kernel -l "Darwin Kernel" -P 10 -S 1 /dev/sdX
   partprobe /dev/sdX
   cgpt show /dev/sdX
   ```

   `cgpt repair` warns that the secondary header is invalid, which is what it then
   fixes. Partition 3 must read `Type: ChromeOS kernel` and `priority=10 tries=0
   successful=1`. Marked successful, it stays bootable however often it is started.

3. Write the kernel partition:

   ```sh
   dd if=puredarwin-sc7180-wormdingler-usb.kpart of=/dev/sdX3 bs=1M conv=fsync
   ```

For a new kernel with the same root, repeat only step 3. Writing the image again
replaces the partition table, so all three steps are needed.

## Booting

The board must be in developer mode, with booting from external disks allowed. If
the firmware refuses the stick, run `enable_dev_usb_boot` as root in ChromeOS.

1. Plug the stick into the USB-C port and restart the board.
2. On the developer mode screen, press Ctrl+U or choose "Boot from external disk".

Left alone, that screen starts the internal disk after 30 seconds. Any restart,
the boot check's own included, therefore ends in the internal system unless the
stick is chosen again. If the screen stays black for more than a few minutes, hold
the power button to turn the board off, then start it again. The desktop image
lights the panel, the other one leaves it black.

Back in the internal system, read the last boot's console:

```sh
sudo scripts/chromebook-ramlog.py
```

## The boot check

With `pdduetcheck=1`, launchd runs `/usr/local/libexec/duetcheck.sh`. It prints
`sw_vers`, `uname`, `mount` and `/dev/dri`, then runs the GL triangle test,
`vulkaninfo --summary`, the Vulkan triangle test and `msmsync`, and reboots. The
output goes to the console, which is the DRAM log, and is also copied to
`/var/log/duetcheck.log` on the stick. The kernel log is saved to
`/var/log/dmesg-boot.0.txt` every 2 s.

Holding the power button erases the DRAM log, but the files on the stick survive
it. To read them from the internal system, copy the root partition and replay its
journal on the copy, so the stick stays as Darwin left it:

```sh
dd if=/dev/sdX2 of=root.ext4 bs=4M
e2fsck -fy root.ext4
mount -o ro,loop root.ext4 /mnt
```

Mounting the stick's root read-write in Linux adds the journal features
`journal_64bit` and `journal_checksum_v3`, which the kernel's ext4 driver does
not take. After changing files on the stick, recreate the journal without them:

```sh
tune2fs -O ^has_journal /dev/sdX2
tune2fs -J size=64 /dev/sdX2
```

## The kernel partition alone

`configs/arm64-lenovo-duet-3.conf` builds `puredarwin-sc7180-wormdingler.kpart`, a
kernel partition with an 8 MiB ramdisk in place of the USB root. Its only program
opens the GPU, prints its parameters and reboots, for early bring-up. It goes in
the stick's kernel partition as in step 3 above, and does not use the stick's
root. Its recorded runs were from the internal disk's second kernel slot, before
the move to USB.

## The board

| | |
|---|---|
| SoC | SC7180: 6 Cortex-A55 (CPUs 0–5) and 2 Cortex-A76 (CPUs 6–7). It boots on an A55. |
| Firmware compatible | `google,wormdingler-sku1024` (rev1, BOE panel) |
| Device trees in the FIT | `sc7180-trogdor-wormdingler-rev1-{boe,boe-rt5682s,inx,inx-rt5682s}`; the firmware picks the one whose compatible matches |
| DRAM | from 0x80000000, 8 GiB in all; the kernel gets 0x100000000–0x280000000 |
| GIC | v3, distributor 0x17a00000, redistributors 0x17a60000 |
| Arch timer | PPIs 1, 2, 3, 0 in the device tree: secure physical 17, non-secure physical 18, virtual 19, hypervisor 16 (INTIDs) |
| Watchdog | APSS watchdog at 0x17c10000, bark on SPI 0 (INTID 32), clocked at 32.768 kHz |
| ramoops | 1 MiB at 0xffec7000, reserved by the firmware |
| Framebuffer | none from the firmware |
| GPU | Adreno 618; GPU and GMU registers from 0x05000000 |
| Storage | eMMC `mmcblk1`: IntKernelA (p1, from sector 8192) and IntKernelB (p2, from sector 73728), 32 MiB each, then the root. Darwin uses none of it |
| USB stick | ESP (p1, from sector 2048), ext4 root (p2, from sector 526336), kernel partition (p3, from sector 8916992, 64 MiB) |

## The boot chain

1. The firmware loads a FIT from the stick's kernel partition. The FIT holds:
   - the loader as an arm64 Linux-format `Image`, `kernel_noload` with lz4 compression;
   - the four wormdingler device trees, with one configuration for each.
2. The loader is built with:
   - `platform = "generic"`;
   - the ring at the ramoops address;
   - the watchdog armed for 0xfffff ticks, about 32 s;
   - an embedded cpio containing:
     - `EFI/BOOT/kernel`: the SC7180 debug kernel collection, with the msm GPU
       driver in it and other boards' drivers left out;
     - `EFI/BOOT/boot-args.txt`;
     - `ramdisk.img.gz`: an 8 MiB ext4 image, only in the kernel partition that
       has no root on the stick.
3. The loader turns the firmware's device tree into the kernel's, as follows:
   - It builds `/arm-io` from the GIC's window, which is 0x17000000 plus 16 MiB.
   - It describes the ring as `uart0` with compatible `pd,ramlog`.
   - It describes the watchdog as `/arm-io/wdt` with compatible `qcom,kpss-wdt`.
   - It puts the virtual timer's INTID on `/arm-io/gic` as `timer-ppi`.
   - It imports the board's own nodes, the GPU included, from the firmware's
     tree. The build rewrites the GPU's interrupt in the device trees to start
     with its GIC INTID, 332, because the kernel reads the first cell of an
     interrupt specifier as the INTID.
4. The kernel mounts the stick's root and runs its launchd. With the ramdisk
   instead, `/sbin/launchd` is a static bring-up init. It:
   - opens `/dev/dri/renderD128`, which starts the GPU;
   - prints the msm parameters;
   - waits ten seconds, then reboots.

   The GPU microcode, `a630_sqe.fw` and `a630_gmu.bin`, is in
   `/Library/Firmware/qcom`.

With the ramdisk, the boot arguments are `-v debug=0x2000a keepsyms=1 serial=3
-nogzalloc_mode no_interrupt_masked_debug=1 rd=md0 pdmsm=1 pdmsmtest=1`.

## The kernel board

`SC7180` is the SC8280XP configuration rebuilt with `-mcpu=cortex-a55`. The
SC8280XP kernel is built for the Cortex-A78C and dies before its console starts,
because the SC7180 boots on an A55. The board's kernel, driver and image changes
are commits on the `darwin` submodule's `tunki` branch. The board header adds two
things:

- `PD_EARLY_RAMLOG_PHYS 0xffec7000`: start-up checkpoints written into the ring.
- `PD_EARLY_FAULT_CATCH`: commented out. It sends EL1 faults to a dump in the
  ring. It is useful only before the console works, because it also stops on
  faults the kernel handles normally, such as the first write to pageable memory.

## The DRAM console

The ring is in the first half of the ramoops region. That half holds two oops
records, and the internal system rewrites only their headers when it boots.

- **Layout:** 8 copies, each 0x10000 bytes. Each copy starts with a header of
  four u32s:
  - magic `PDRL`;
  - head (bytes ever written);
  - data size, 0xfff0;
  - boot count.

  The ring data follows the header.
- **Writers:**
  - the loader;
  - the kernel's checkpoints;
  - after the checkpoints, the kernel's own `pd,ramlog` console.
- **Reading it back:** the reader takes the bitwise majority of the 8 copies,
  because the internal system's boot rewrites a few bytes of copies 0 and 4. When two CPUs
  print at once, a copy can miss a byte, and the copies' heads drift apart by a
  byte or two. The reader then votes only over the largest group of copies that
  agree on the head. The reader first
  unbinds the ramoops driver. On this board, `read()` of `/dev/mem` fails over
  the region with EFAULT, but `mmap()` works.
- **Lost area:** the loader's progress marks after the rings, at 0x80000 into
  the region, fall in the internal system's console zone and are lost.

Checkpoints are single letters. They come straight after the loader's
`[EBS] jumping to kernel`:

| Mark | Where |
|---|---|
| `K` | kernel entry, `start_first_cpu` |
| `1` | boot arguments and stacks set up |
| `2` | bootstrap mappings built; the ring's 32 MiB block is mapped V=P as device memory |
| `3` | translation setup next |
| `4` | TTBRs, MAIR and TLB invalidate done |
| `M` / `m` | the MMU goes on / is on |
| `t` | running at the kernel's virtual address |
| `a` `b` | `arm_init` entry, image rebased |
| `c` | `cpu_data_init` |
| `d` | `PE_init_platform` |
| `e` | `ml_parse_cpu_topology` |
| `f` `g` | before and after `kernel_startup_bootstrap` |
| `h` `i` | before `arm_vm_init`, and the ring mapped after it |
| `j` | `kprintf` set up |
| `k` | `PE_init_printf`; the kernel's console takes over |

A healthy start reads `K1234Mmabcdefghijk`, followed by `printf initialized`.

## Bring-up log

Runs 1 to 14 started from the internal disk's second kernel slot, slot B, set to
boot once and fall back to slot A. That is no longer needed.

1. **SC8280XP kernel collection.** The loader ran all the way: it parsed the
   device tree, unpacked the 41 MB collection and the ramdisk, exited boot
   services, and wrote `jumping to kernel`. Nothing came from the kernel after
   that. Cause: the kernel is built for the Cortex-A78C.
2. **SC7180 board (A55), with checkpoints and the fault catcher.** All
   checkpoints appeared. The console came up with the banner
   `Darwin Kernel Version 25.5.0 ... DEBUG_ARM64_SC7180`. VM, zones, the
   scheduler on 8 CPUs, KDP and IOKit followed. The run then stopped on a write
   fault in `memmove`, called from `OSKextSavedMutableSegment::initWithSegment`.
   That was the first write to pageable kernel memory, a fault the kernel
   handles itself. The fault catcher stopped the boot there, so it is now off.
3. **Without the fault catcher.** Kext loading, IOMedia, the HID shim and the GIC
   driver ran: `PDArmGIC: configured ... timer PPI 19`. BSD came up. The console
   then stopped mid-word in `PD-CPU` start-up. There were two causes:
   - **Timer:** the kernel's GICv3 interrupt path recognised the timer only at
     INTID 27, the SC8280XP's. Once the GIC driver enabled INTID 19, every timer
     interrupt was acknowledged and dropped.
   - **Watchdog:** only the Allwinner board's code pets the loader's watchdog, so
     it reset the board about 32 s after the loader started.

   Fixed in the kernel's `osfmk/arm64/sleh.c` and `cpu.c`. The timer's
   INTID now comes from `/arm-io/gic` `timer-ppi`. The watchdog in
   `/arm-io/wdt` is petted from the timer interrupt and the idle loop.
4. **With the timer and watchdog fixes.** The boot runs to the end:
   - PSCI 1.1 `CPU_ON` starts CPUs 1–7, the two A76 cores included.
   - The ext4 ramdisk mounts as root, and `/sbin/launchd` runs.
   - `/dev/dri/renderD128` does not exist (error 2), so the init waits and then
     reboots.
   - The reboot is clean: the kernel syncs, unmounts and logs `MACH Reboot`, and
     the board returns to slot A.

   Output from several CPUs interleaves in the ring once they are all running.
5. **With the GPU driver in the kernel collection.** Run 4 printed nothing from
   the msm driver, because the SC7180 collection did not include it. With it
   included and the GPU's interrupt rewritten:
   - The driver attaches to `gpu@5000000` and sets up the GPU's SMMU.
   - Opening the render node loads both firmware files, powers the GMU, starts
     HFI and starts the command processor.
   - The self-test buffer runs: fence 1 signals through the GPU's interrupt, and
     the GPU writes the marker `0xc0ffee01`.
   - Every `GET_PARAM` from the init fails with EINVAL, because the init asked
     for pipe 0.
6. **With the init asking for the 3D pipe** (`MSM_PIPE_3D0`, 0x10), the
   parameters read back as:

   | Parameter | Value |
   | --- | --- |
   | GPU ID | 618 |
   | Chip ID | 0x06010800 |
   | GMEM size | 512 KiB |
   | GMEM base | 0x100000 |
   | Maximum frequency | 825 MHz |
   | VA start | 0x100000000 |
   | Timestamp | EINVAL: the driver does not answer it yet |

7. **The timestamp parameter.** The driver answers `MSM_PARAM_TIMESTAMP` from
   the GPU's always-on counter, which it reads only while the GPU runs.
8. **Built from the darwin submodule.** The GPU stopped attaching:
   `iommus (8 bytes) does not fit iommu@5040000's 1 cells`, then init failed
   with error 19. The phandle search ran while the device tree was still
   changing, and stopped at the first change. It now walks the tree again, as
   the search by compatible already did. The GPU attached again, and the
   timestamp read back as 0x4d5c37.
9. **USB host.** The DWC3 core reads GSNPSID 0x5533330a, a DWC_usb3 rather than
   the DWC_usb31 the xHCI driver took, and the firmware leaves it in host mode.
   With it accepted and its interrupt rewritten to its INTID, 165, the two hubs
   and the keyboard cover enumerate. With USB and the GPU on together, every
   boot then stopped with a kernel data abort in `lck_ticket_assert_owned`.
   Either one alone was clean.
10. **The cause: the early I/O mapping.** Before the kernel's VM was up,
   `io_map` reserved virtual space for `size` bytes, but mapped every page the
   range touched. The DRAM log starts 0x3000 into a 16 KiB page, so its last
   page shared a virtual address with the next early mapping, the per-CPU data.
   Once the log was about 53 KB long, console text overwrote CPU 1's processor
   structure. Only boots with both USB and the GPU on logged that much. With the
   reservation covering every mapped page, the boot with both ran clean, and
   all 8 copies of the log hold text right to their ends.
11. **The full image, first boot.** The xHCI driver found the stick, and the
   kernel mounted its root by UUID, read-write. launchd started, then
   mDNSResponder, dbus, configd and ntpd. The GPU loaded its firmware and
   started. The board was then reset after about 165 s, and the reset erased
   the DRAM log. Only the kernel log saved on the stick was left.
12. **With the check's output on the stick.** `msmsync` passed 33 checks:
   - submits with in and out syncobjs, the reset and timeline cases;
   - a sync file waking `poll` and `select`;
   - a chain of 100 submits, each waiting on the last, at 147 µs each;
   - a 3 s deadline that waits for its fence.

   It then hung in the next step, a 300 ms deadline on a syncobj that never
   gets a fence. Neither the deadline nor `timeout`'s signals ended the wait,
   so the board had to be turned off.
13. **With `msmsync` last, in the background.**
   - `pdgltri`: EGL 1.5, `GL_RENDERER FD618`, OpenGL ES 3.2. The triangle is
     drawn and read back.
   - `vulkaninfo`: Turnip Adreno (TM) 618, Vulkan 1.3.354, device ID
     0x6010800.
   - `pdvktri`: the fence signals, and the covered pixels (1352 of 4096) and
     sampled colours match the reference. Only the whole-image hash differs.
     PASS.
   - The reboot is clean. The ext4 root unmounts with no checksum failures and
     no I/O errors, then `MACH Reboot` and a warm reset, so the DRAM log
     survives.

14. **The panel and the desktop.** The kernel lights the internal panel and shows
   the text console on it. With the desktop image, the Argon desktop comes up,
   drawn by the Adreno 618. The keyboard cover and touchpad work.
15. **Started from the stick.** With the kernel partition on the USB stick too, the
   firmware starts it from "Boot from external disk", and the internal disk is no
   longer written. The touchscreen moves the pointer. A stylus and gestures with
   several fingers are not supported.
16. **`msmsync` to the end.** The 300 ms deadline that hung in run 12 now times out
   after 302 ms. The kernel had compared deadlines with the uptime in place of the
   calendar clock, and never told the driver of a pending signal. A wait without a
   deadline now ends with EINTR when a signal arrives, and all checks pass.

## Open items

- The USB stick logs many `BOT ... command failed` lines. Reads and writes are
  not affected.
- There is no Wi-Fi driver, and the clock starts at 2026-01-01 with nothing to
  set it from.
- The debug kernel logs a backtrace for each of the msm driver's physical
  memory descriptors over managed pages. The boot is not affected.
- The NVRAM sync at reboot fails harmlessly. The board has no NVRAM controller
  for the kernel.
- The image build does not make the stick's kernel partition, so it is added by
  hand.
- The Acer Chromebook 513 (lazor) has the same SoC but has not been tried. It
  would need its own device trees and its own ramoops address.
- A release kernel. The ramdisk's init is a static executable, and the kernel
  refuses those outside development and debug builds. The full image has no
  such init.
