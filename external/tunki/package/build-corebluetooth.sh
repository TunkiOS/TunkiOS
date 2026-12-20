#!/usr/bin/env bash
# Build the framework against the same Darwin SDK and pinned Bluetooth sources
# used for the validation image. The public wrapper links the private UUID
# library and the platform C ABI; the GATT host remains in the daemon.
set -euo pipefail
frameworks=$1
platform=$2
vendor=$3
work=$4
target=$5
sdk=$6
resource=$7
runtime=$8
linker=$9
shift 9
jobs=$1
shift
source_dir="$frameworks/Frameworks/CoreBluetooth"
arch=${target%%-*}
mkdir -p "$work/private/Sources" "$work/objects" "$work/frameworks" "$work/cache" "$work/config" "$work/security"
cp -R "$source_dir/Private/Sources/." "$work/private/Sources/"
cat > "$work/private/Package.swift" <<MANIFEST
// swift-tools-version: 6.2
import PackageDescription
let package = Package(
    name: "CoreBluetoothPrivate",
    platforms: [.macOS(.v13)],
    products: [.library(name: "CoreBluetoothPrivate", type: .dynamic, targets: ["CoreBluetoothPrivate"])],
    dependencies: [.package(path: "$vendor/Bluetooth", traits: ["DisableCoreBluetoothInterop"])],
    targets: [.target(name: "CoreBluetoothPrivate", dependencies: [.product(name: "Bluetooth", package: "Bluetooth")])]
)
MANIFEST

swift_flags=(-Xcc -U__OPTIMIZE__)
if [[ -n "$resource" ]]; then
    swift_flags+=(-resource-dir "$resource" -I "$runtime" -I "$runtime/_FoundationCShims" -L "$runtime")
fi
if [[ -n "$linker" ]]; then swift_flags+=("-ld-path=$linker"); fi
for path in "$@"; do swift_flags+=(-F "$path"); done
package_flags=()
for flag in "${swift_flags[@]}"; do package_flags+=(-Xswiftc "$flag"); done
private_install=/System/Library/PrivateFrameworks/CoreBluetoothPrivate.framework/Versions/A/CoreBluetoothPrivate
swift_args=(--package-path "$work/private" --scratch-path "$work/private-build" --build-system native
    --disable-sandbox --cache-path "$work/cache" --config-path "$work/config" --security-path "$work/security"
    --configuration release --triple "$target" --sdk "$sdk" -j "$jobs")
swift build "${swift_args[@]}" "${package_flags[@]}" --product CoreBluetoothPrivate \
    -Xlinker -install_name -Xlinker "$private_install" \
    -Xlinker -compatibility_version -Xlinker 1.0.0 -Xlinker -current_version -Xlinker 1.0.0
private_bin=$(swift build "${swift_args[@]}" --show-bin-path)
private_bundle="$work/frameworks/CoreBluetoothPrivate.framework"
mkdir -p "$private_bundle/Versions/A/Modules/CoreBluetoothPrivate.swiftmodule"
cp "$private_bin/libCoreBluetoothPrivate.dylib" "$private_bundle/Versions/A/CoreBluetoothPrivate"
cp "$private_bin/Modules/CoreBluetoothPrivate.swiftmodule" "$private_bundle/Versions/A/Modules/CoreBluetoothPrivate.swiftmodule/$arch-apple-macos.swiftmodule"
ln -sfn A "$private_bundle/Versions/Current"
ln -sfn Versions/Current/CoreBluetoothPrivate "$private_bundle/CoreBluetoothPrivate"
ln -sfn Versions/Current/Modules "$private_bundle/Modules"

objects=()
for file in "$source_dir/Sources/"*.m; do
    object="$work/objects/$(basename "${file%.m}").o"
    clang -target "$target" -isysroot "$sdk" -fobjc-arc -fmodules -O2 -fPIC \
        -I "$source_dir/include" -c "$file" -o "$object"
    objects+=("$object")
done

bundle="$work/frameworks/CoreBluetooth.framework"
mkdir -p "$bundle/Versions/A/Headers" "$bundle/Versions/A/Modules/CoreBluetooth.swiftmodule"
swiftc -target "$target" -sdk "$sdk" "${swift_flags[@]}" \
    -parse-as-library -module-name CoreBluetooth -import-underlying-module -enable-library-evolution \
    -swift-version 5 -O -whole-module-optimization -emit-library -emit-module \
    -no-verify-emitted-module-interface \
    -emit-module-path "$bundle/Versions/A/Modules/CoreBluetooth.swiftmodule/$arch-apple-macos.swiftmodule" \
    -emit-module-interface-path "$bundle/Versions/A/Modules/CoreBluetooth.swiftmodule/$arch-apple-macos.swiftinterface" \
    -I "$source_dir/include" -I "$platform/include" -I "$private_bin/Modules" \
    -L "$private_bin" -lCoreBluetoothPrivate "$source_dir/Sources/"*.swift "${objects[@]}" \
    -Xlinker -install_name -Xlinker /System/Library/Frameworks/CoreBluetooth.framework/Versions/A/CoreBluetooth \
    -Xlinker -compatibility_version -Xlinker 1.0.0 -Xlinker -current_version -Xlinker 1.0.0 \
    -o "$bundle/Versions/A/CoreBluetooth"
cp -R "$source_dir/include/CoreBluetooth/." "$bundle/Versions/A/Headers/"
cat > "$bundle/Versions/A/Modules/module.modulemap" <<'MAP'
framework module CoreBluetooth {
    umbrella header "CoreBluetooth.h"
    export *
}
MAP
ln -sfn A "$bundle/Versions/Current"
ln -sfn Versions/Current/CoreBluetooth "$bundle/CoreBluetooth"
ln -sfn Versions/Current/Headers "$bundle/Headers"
ln -sfn Versions/Current/Modules "$bundle/Modules"
