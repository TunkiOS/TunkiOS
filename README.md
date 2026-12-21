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

libobjc and Foundation stay the base's. SwiftUI is the first framework to
be replaced.

## License

MIT, see LICENSE. The base tree keeps its own licenses.
