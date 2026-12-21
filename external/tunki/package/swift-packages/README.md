# Swift packages

One recipe per Swift package that the frameworks and apps import, each its own
derivation (`puredarwin-swift-<identity>`), built for PureDarwin the way the
base builds CryptoKit and System: every module is compiled with `swiftc` and
`clang` against the PureDarwin SDK and Swift runtime, without SwiftPM.

| Module kind | Installed as |
| --- | --- |
| Swift | `/System/Library/Frameworks/<Module>.framework` |
| C | `/usr/lib/swift-packages/lib<Module>.dylib`, headers and module map in `/usr/include/swift-packages/<Module>` |
| System library | its module map and headers in `/usr/include/swift-packages/<Module>` |

Macros, and the generators that build plugins run, are compiled for the build
machine. Their modules are static libraries in `share/swift-packages/host`
of the package that provides them; swift-syntax is built only that way.

## Files

- `<identity>.nix`: a package's recipe, its pinned source and its modules.
  Generated: regenerate rather than edit.
- `packages.nix`: the recipes by identity. Generated.
- `mk-swift-package.nix`: sets up the toolchain and runs `build.py`.
- `build.py`: compiles a package's modules from its recipe's spec. Each output
  records its modules in `share/swift-packages/<identity>.json`, where the
  packages that import them find them.
- `default.nix`: the scope. `swift-packages` is every package in one tree.

## Regenerating

From the app's `Package.resolved` and manifest, with each pinned package
checked out under one directory and its `fetchFromGitHub` hash at hand:

```sh
swift package dump-package > app.json   # in the app's package
scripts/gen-swift-package-recipes.py --manifest app.json \
    --resolved Package.resolved --sources checkouts --hashes hashes.txt \
    --out external/tunki/package/swift-packages
```

The generator enables traits as SwiftPM does, from the app's requests down,
and builds every library product of each package for Darwin. It leaves out
SDL, modules that import XCTest or Testing, and the modules in its `EXCLUDED`
table, which do not build for Darwin. Build plugins are described in its
`PLUGINS` table as the commands they run.

`build.py` also runs outside Nix, against the macOS SDK, to check a package
before CI does:

```sh
python3 build.py --spec spec.json --src checkout --out out --work work \
    --swiftc "$(xcrun -f swiftc)" --clang "$(xcrun -f clang)" \
    --target arm64-apple-macosx14.0 --sdk "$(xcrun --show-sdk-path)" \
    --host-swift-flag=-sdk --host-swift-flag="$(xcrun --show-sdk-path)" \
    --dep <output of each package it imports>
```

The generator's `--spec-dir` writes the specs as JSON for this.
