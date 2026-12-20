#!/usr/bin/env bash
# Build the framework against the same Darwin SDK and pinned Bluetooth sources
# used for the validation image. The public wrapper links the private UUID
# library and the platform C ABI; the GATT host remains in the daemon.
set -euo pipefail
frameworks=$1
platform=$2
daemon_build=$3
work=$4
target=$5
sdk=$6
resource=$7
runtime=$8
linker=$9
shift 9
source_dir="$frameworks/Frameworks/CoreBluetooth"
arch=${target%%-*}
mkdir -p "$work/objects" "$work/frameworks"
swift_flags=(-Xcc -U__OPTIMIZE__)
if [[ -n "$resource" ]]; then
    swift_flags+=(-resource-dir "$resource" -I "$runtime" -I "$runtime/_FoundationCShims" -L "$runtime")
fi
if [[ -n "$linker" ]]; then swift_flags+=("-ld-path=$linker"); fi
for path in "$@"; do swift_flags+=(-F "$path"); done
private_install=/System/Library/PrivateFrameworks/CoreBluetoothPrivate.framework/Versions/A/CoreBluetoothPrivate
private_bundle="$work/frameworks/CoreBluetoothPrivate.framework"
mkdir -p "$private_bundle/Versions/A/Modules/CoreBluetoothPrivate.swiftmodule"
private_modules="$private_bundle/Versions/A/Modules/CoreBluetoothPrivate.swiftmodule"
swiftc -target "$target" -sdk "$sdk" "${swift_flags[@]}" \
    -parse-as-library -module-name CoreBluetoothPrivate -swift-version 6 -O \
    -emit-library -emit-module -emit-module-path "$private_modules/$arch-apple-macos.swiftmodule" \
    -I "$daemon_build/swift" -L "$daemon_build/lib" -lBluetooth \
    "$source_dir/Private/Sources/CoreBluetoothPrivate/"*.swift \
    -Xlinker -install_name -Xlinker "$private_install" \
    -Xlinker -compatibility_version -Xlinker 1.0.0 -Xlinker -current_version -Xlinker 1.0.0 \
    -Xlinker -rpath -Xlinker /usr/lib \
    -o "$private_bundle/Versions/A/CoreBluetoothPrivate"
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
    -I "$source_dir/include" -I "$platform/include" -I "$private_bundle/Versions/A/Modules" -I "$daemon_build/swift" \
    -L "$daemon_build/lib" -lBluetooth -F "$work/frameworks" -framework CoreBluetoothPrivate "$source_dir/Sources/"*.swift "${objects[@]}" \
    -Xlinker -install_name -Xlinker /System/Library/Frameworks/CoreBluetooth.framework/Versions/A/CoreBluetooth \
    -Xlinker -compatibility_version -Xlinker 1.0.0 -Xlinker -current_version -Xlinker 1.0.0 \
    -Xlinker -rpath -Xlinker /usr/lib \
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
