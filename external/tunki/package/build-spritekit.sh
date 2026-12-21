#!/usr/bin/env bash
# Builds SpriteKit.framework and SpriteKitPrivate.framework from the frameworks
# repository without SwiftPM, as Scripts/build-implemented-framework.sh lays
# them out. SpriteKitPrivate runs on swift-sprite's libraries, which come from
# the swift-sprite package's dev output (modules in macosx/<arch>, libraries
# in macosx); SpriteKit implements the SDK's Objective-C interface over it.
#
# Usage: build-spritekit.sh <frameworks> <swift packages> <work> <target> <sdk>
#            <resource dir or ""> <runtime or ""> <linker or "">
set -euo pipefail
frameworks=$1
packages=$2
work=$3
target=$4
sdk=$5
resource=$6
runtime=$7
linker=$8
source_dir="$frameworks/Frameworks/SpriteKit"
arch=${target%%-*}
triple=$arch-apple-macos
out="$work/frameworks"
mkdir -p "$work/objects" "$out"

swift_flags=(-target "$target" -sdk "$sdk" -Xcc -U__OPTIMIZE__)
if [[ -n "$resource" ]]; then
    swift_flags+=(-resource-dir "$resource" -I "$runtime" -I "$runtime/_FoundationCShims" -L "$runtime")
fi
if [[ -n "$linker" ]]; then swift_flags+=("-ld-path=$linker"); fi
# The SDK's own Swift modules (CoreGraphics, simd and the rest) are searched
# before the packages', as the frameworks package does for SpriteKit. AppKit's
# is found in its framework.
swift_flags+=(-I "$sdk/usr/lib/swift")
swift_flags+=(-I "$packages/macosx/$arch" -I "$packages" -L "$packages/macosx")
swift_flags+=(-Xlinker -rpath -Xlinker /usr/lib/swift)
sprite_libraries=(-lSpriteCore -lSpriteGraph -lSpritePhysics -lSpriteScene -lSpriteFormats)

# SpriteKitPrivate: the engine adapter, a private framework.
private_install=/System/Library/PrivateFrameworks/SpriteKitPrivate.framework/Versions/A/SpriteKitPrivate
private_bundle="$out/SpriteKitPrivate.framework"
private_modules="$private_bundle/Versions/A/Modules/SpriteKitPrivate.swiftmodule"
mkdir -p "$private_modules"
swiftc "${swift_flags[@]}" \
    -parse-as-library -module-name SpriteKitPrivate -swift-version 5 -O -whole-module-optimization \
    -emit-library -emit-module -emit-module-path "$private_modules/$triple.swiftmodule" \
    "$source_dir/Private/Sources/SpriteKitPrivate/"*.swift "${sprite_libraries[@]}" \
    -Xlinker -install_name -Xlinker "$private_install" \
    -Xlinker -compatibility_version -Xlinker 1.0.0 -Xlinker -current_version -Xlinker 1.0.0 \
    -o "$private_bundle/Versions/A/SpriteKitPrivate"
ln -sfn A "$private_bundle/Versions/Current"
ln -sfn Versions/Current/SpriteKitPrivate "$private_bundle/SpriteKitPrivate"
ln -sfn Versions/Current/Modules "$private_bundle/Modules"

# SpriteKit: the headers first, so that <SpriteKit/SpriteKit.h> is ours and
# not the SDK's, for the Objective-C constants and for the Swift.
bundle="$out/SpriteKit.framework"
modules="$bundle/Versions/A/Modules"
mkdir -p "$bundle/Versions/A/Headers" "$modules/SpriteKit.swiftmodule"
cp "$source_dir/include/SpriteKit/"*.h "$bundle/Versions/A/Headers/"
cat > "$modules/module.modulemap" <<'MAP'
framework module SpriteKit {
    umbrella header "SpriteKit.h"
    export *
    module * { export * }
}
MAP
ln -sfn A "$bundle/Versions/Current"
ln -sfn Versions/Current/Headers "$bundle/Headers"
ln -sfn Versions/Current/Modules "$bundle/Modules"

objects=()
for file in "$source_dir/Sources/"*.m; do
    object="$work/objects/$(basename "${file%.m}").o"
    clang -target "$target" -isysroot "$sdk" -F "$out" -fobjc-arc -fno-modules -O2 -fPIC \
        -c "$file" -o "$object"
    objects+=("$object")
done

swiftc "${swift_flags[@]}" -F "$out" \
    -parse-as-library -module-name SpriteKit -import-underlying-module -enable-library-evolution \
    -swift-version 5 -O -whole-module-optimization -emit-library -emit-module \
    -no-verify-emitted-module-interface \
    -emit-module-path "$modules/SpriteKit.swiftmodule/$triple.swiftmodule" \
    -emit-module-interface-path "$modules/SpriteKit.swiftmodule/$triple.swiftinterface" \
    "$source_dir/Sources/"*.swift "${objects[@]}" \
    -framework SpriteKitPrivate "${sprite_libraries[@]}" \
    -Xlinker -install_name -Xlinker /System/Library/Frameworks/SpriteKit.framework/Versions/A/SpriteKit \
    -Xlinker -compatibility_version -Xlinker 1.0.0 -Xlinker -current_version -Xlinker 1.0.0 \
    -o "$bundle/Versions/A/SpriteKit"
ln -sfn Versions/Current/SpriteKit "$bundle/SpriteKit"
