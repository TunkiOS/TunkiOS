# TunkiOS

Darwin OS with Swift frameworks, built for ABI compatibility with macOS by
clean-room reimplementation.

TunkiOS takes its kernel, boot and hardware support from a base tree and
swaps in the frameworks from [TunkiOS/frameworks](https://github.com/TunkiOS/frameworks).
The base is the `darwin` submodule, whose `tunki` branch holds the
changes TunkiOS makes to it. It is fetched at the revision the submodule pins and
given the packages in `external/tunki/`.

## Layout

- `configs/` one file per target: the image to build and what goes in it.
- `darwin/` the base tree, on its `tunki` branch.
- `frameworks/`, `daemons/`, `platform/`, `drivers/` the other TunkiOS
  repositories, at the revisions the images build.
- `patches/base/pending/` base changes held until what they need is in the base.
- `external/tunki/` packages that replace the base's, listed in `overrides.nix`.
- `scripts/` fetch and build steps the Makefile calls.

## Building

On Linux with Nix and flakes (60 GB free):

```sh
make            # amd64 UEFI image, output/amd64-uefi/result
make vm         # boot it in QEMU
```

The full GUI images carry the Wayland desktop over the full userland:

```sh
make CONFIG=amd64-uefi-full   # amd64 UEFI, output/amd64-uefi-full/result
make CONFIG=arm64-uefi-full   # arm64 UEFI for QEMU's virt machine, output/arm64-uefi-full/result
```

The Bluetooth validation image builds the Swift `bluetoothd` package from a
revision the daemons submodule pins and stages the daemon, utility, launch service, Darwin PAL
Bluetooth provider and CoreBluetooth frameworks with matching interface
versions. All dependency sources are fetched before the isolated image build.
It can be built with:

```sh
scripts/prepare.sh configs/amd64-uefi-bluetoothd.conf output/amd64-uefi-bluetoothd
scripts/build.sh configs/amd64-uefi-bluetoothd.conf output/amd64-uefi-bluetoothd
```

The regular `amd64-uefi.conf` remains available during Bluetooth hardware and
bond-migration acceptance testing.

The SC7180 Chromebook kernel partition (trogdor wormdingler, the Lenovo
IdeaPad Duet 3) RAM-boots the kernel once from the board's second kernel
slot, in developer mode:

```sh
scripts/prepare.sh configs/arm64-chromebook-sc7180.conf output/arm64-chromebook-sc7180
scripts/build.sh configs/arm64-chromebook-sc7180.conf output/arm64-chromebook-sc7180
```

`configs/arm64-lenovo-duet-3.conf` builds the same partition under the
device's name.

On the board, as root, write `puredarwin-sc7180-wormdingler.kpart` to the
second kernel partition, mark it to boot once with
`cgpt add -i 2 -P 15 -T 1 -S 0 <disk>` and reboot. The board has no
reachable serial port, so the console goes to DRAM. After the board returns
to the first slot, `scripts/chromebook-ramlog.py` prints it.

libobjc and Foundation stay the base's. SwiftUI is the first framework to
be replaced.

## License

MIT, see LICENSE. The base tree keeps its own licenses.
