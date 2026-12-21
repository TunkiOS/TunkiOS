# SC7180 Chromebook (trogdor wormdingler)

The Lenovo IdeaPad Duet 3: a Qualcomm SC7180 tablet. It boots the kernel once,
in RAM, from its second ChromeOS kernel slot. The board has no serial port that
can be reached without a debug cable, so the console goes to DRAM. The system in
the first slot reads it back after the board resets.

Status: the kernel boots to its console and runs the whole way. It brings up all
8 CPUs, mounts the ramdisk, runs its init and reboots cleanly. The msm GPU driver
attaches, starts the Adreno 618 and passes its self-test. The bring-up log below
says what each run showed.

## Building and booting

```sh
scripts/prepare.sh configs/arm64-chromebook-sc7180.conf output/arm64-chromebook-sc7180
scripts/build.sh configs/arm64-chromebook-sc7180.conf output/arm64-chromebook-sc7180
```

The result is `puredarwin-sc7180-wormdingler.kpart`, a kernel partition signed
with the developer keys. The board must be in developer mode. On the board, as
root:

```sh
dd if=puredarwin-sc7180-wormdingler.kpart of=/dev/mmcblk1p2 bs=1M conv=fsync
cgpt add -i 2 -P 15 -T 1 -S 0 /dev/mmcblk1
reboot
```

Priority 15 with one try and not-successful makes the firmware try slot B once.
The next boot falls back to slot A on its own: either the test init reboots, or
the watchdog resets a hang. After that boot:

```sh
sudo scripts/chromebook-ramlog.py
```

If the screen stays black for more than a few minutes, hold the power button to
turn the board off. Slot B has used its try, so the next boot is slot A.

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
| Storage | eMMC `mmcblk1`: IntKernelA (p1, from sector 8192) and IntKernelB (p2, from sector 73728), 32 MiB each, then the root |

## The boot chain

1. The firmware loads a FIT from the kernel partition. The FIT holds:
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
     - `ramdisk.img.gz`: an 8 MiB ext4 image.
3. The loader turns the firmware's device tree into the kernel's, as follows:
   - It builds `/arm-io` from the GIC's window, which is 0x17000000 plus 16 MiB.
   - It describes the ring as `uart0` with compatible `pd,ramlog`.
   - It describes the watchdog as `/arm-io/wdt` with compatible `qcom,kpss-wdt`.
   - It puts the virtual timer's INTID on `/arm-io/gic` as `timer-ppi`.
   - It imports the board's own nodes, the GPU included, from the firmware's
     tree. The build rewrites the GPU's interrupt in the device trees to start
     with its GIC INTID, 332, because the kernel reads the first cell of an
     interrupt specifier as the INTID.
4. The ramdisk's `/sbin/launchd` is a static bring-up init. It:
   - opens `/dev/dri/renderD128`, which starts the GPU;
   - prints the msm parameters;
   - waits ten seconds, then reboots.

   The GPU microcode, `a630_sqe.fw` and `a630_gmu.bin`, is in
   `/Library/Firmware/qcom`.

Boot arguments: `-v debug=0x2000a keepsyms=1 serial=3 -nogzalloc_mode
no_interrupt_masked_debug=1 rd=md0 pdmsm=1 pdmsmtest=1`.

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
records, and the system in slot A rewrites only their headers when it boots.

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
  because slot A's boot rewrites a few bytes of copies 0 and 4. When two CPUs
  print at once, a copy can miss a byte, and the copies' heads drift apart by a
  byte or two. The reader then votes only over the largest group of copies that
  agree on the head. The reader first
  unbinds the ramoops driver. On this board, `read()` of `/dev/mem` fails over
  the region with EFAULT, but `mmap()` works.
- **Lost area:** the loader's progress marks after the rings, at 0x80000 into
  the region, fall in slot A's console zone and are lost.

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

## Open items

- The msm driver has no answer for `MSM_PARAM_TIMESTAMP`, which timer queries
  need.
- The debug kernel logs a backtrace for each of the msm driver's physical
  memory descriptors over managed pages. The boot is not affected.
- There is no display: the panel is not driven, so `pdmsmtest=2`'s
  framebuffer box cannot be seen.
- The NVRAM sync at reboot fails harmlessly. The board has no NVRAM controller
  for the kernel.
- The Acer Chromebook 513 (lazor) has the same SoC but has not been tried. It
  would need its own device trees and its own ramoops address.
- A release kernel. The ramdisk's init is a static executable, and the kernel
  refuses those outside development and debug builds.
