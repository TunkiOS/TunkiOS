# TunkiOS

Darwin OS with Swift frameworks, built for ABI compatibility with macOS by
clean-room reimplementation.

TunkiOS takes its kernel, boot and hardware support from a base tree and
swaps in the frameworks from [TunkiOS/frameworks](https://github.com/TunkiOS/frameworks),
the way a Buildroot external tree extends Buildroot. Nothing here forks the
base: it is fetched at the revision a config pins, patched with the files in
`patches/base/`, and given the packages in `external/tunki/`.

## Layout

- `configs/` one file per target: pinned revisions and the image to build.
- `patches/base/` patches applied to the base tree, in order.
- `external/tunki/` packages that replace the base's, listed in `overrides.nix`.
- `scripts/` fetch-and-patch and build steps the Makefile calls.

## Building

On Linux with Nix and flakes (60 GB free):

```sh
make            # amd64 UEFI image, output/amd64-uefi/result
make vm         # boot it in QEMU
```

libobjc and Foundation stay the base's. SwiftUI is the first framework to
be replaced.

## License

MIT, see LICENSE. The base tree keeps its own licenses.
