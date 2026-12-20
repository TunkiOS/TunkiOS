{ stdenv
, lib
, fetchFromGitHub
, cmake
, ldid
, swiftToolchain
, swiftHostXML
, swiftHostClang
, swiftHostLibc
, nativeLd
, swiftRuntime
, swiftSupplemental
, swiftFoundation
, swiftFoundationOverlay
, cryptokit
, swiftSysroot
, daemons
, platform
, platformSource
, frameworks
, targetTriple ? "x86_64-apple-darwin20.4"
}:

let
  arch = if lib.hasPrefix "arm64" targetTriple then "arm64" else "x86_64";
  swiftSrc = fetchFromGitHub {
    owner = "swiftlang";
    repo = "swift";
    rev = "swift-6.4.4-RELEASE";
    hash = "sha256-lfgmY0h9E0gZnEprciLF2O+Nr6HUPFrWUpLiBbQtrMw=";
  };
in stdenv.mkDerivation {
  pname = "bluetoothd";
  version = "1";
  src = daemons;
  nativeBuildInputs = [ cmake swiftToolchain swiftHostClang ldid ];
  dontConfigure = true;
  dontFixup = true;

  buildPhase = ''
    runHook preBuild
    # The Ubuntu SwiftPM host executable requires libxml2.so.2, whereas the
    # pinned Nixpkgs default libxml2 uses a newer SONAME.
    export LD_LIBRARY_PATH="${lib.makeLibraryPath [ swiftHostXML ]}''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
    work="$TMPDIR/bluetooth-build"
    jobs="''${NIX_BUILD_CORES:-2}"
    if [ "$jobs" -lt 1 ]; then jobs=2; fi
    mkdir -p "$work/stage" "$work/cache" "$work/config" "$work/security" "$work/module-cache"
    export XDG_CACHE_HOME="$work/cache"
    export CLANG_MODULE_CACHE_PATH="$work/module-cache"
    # Manifest and generator executables link against Linux even in a Darwin
    # cross build. Use the native wrapped linker to find the Nix libc and CRT.
    cat > "$work/host-clang" <<'EOF'
    #!${stdenv.shell}
    for argument in "$@"; do
      case "$argument" in
        *-apple-*) exec ${swiftToolchain}/bin/clang "$@" ;;
      esac
    done
    exec ${swiftHostClang}/bin/clang "$@" -fuse-ld=bfd
    EOF
    # Swift's Clang importer discovers libc from the compiler sysroot, rather
    # than CPATH. Build a Linux sysroot view for host-only module imports.
    mkdir -p "$work/host-sysroot/usr"
    ln -s ${swiftHostLibc.dev}/include "$work/host-sysroot/usr/include"
    cat > "$work/host-frontend" <<'EOF'
    #!${stdenv.shell}
    for argument in "$@"; do
      case "$argument" in
        *-apple-*) exec ${swiftToolchain}/bin/swift-frontend "$@" ;;
      esac
    done
    host_sysroot="$(dirname "$0")/host-sysroot"
    exec ${swiftToolchain}/bin/swift-frontend "$@" -Xcc "--sysroot=$host_sysroot"
    EOF
    chmod +x "$work/host-clang" "$work/host-frontend"
    export SWIFT_DRIVER_CLANG_EXEC="$work/host-clang"
    export SWIFT_DRIVER_SWIFT_FRONTEND_EXEC="$work/host-frontend"
    printf '%s\n' 'import Glibc' 'print("Swift host environment ready")' > "$work/host-probe.swift"
    swiftc -v -module-cache-path "$work/module-cache" "$work/host-probe.swift" -o "$work/host-probe"
    "$work/host-probe"
    ln -s ${swiftSysroot} "$work/MacOSX14.5.sdk"
    # The daemon and CoreBluetooth only need the runtime, supplemental
    # overlays and Foundation. The UI framework bundle is built independently
    # by images that include graphics.
    for package in ${swiftRuntime.dev} ${swiftRuntime} ${swiftSupplemental.dev} ${swiftSupplemental} ${swiftFoundation.dev} ${swiftFoundation} ${swiftFoundationOverlay.dev} ${swiftFoundationOverlay}; do
      cp -rT --no-preserve=mode "$package/usr/lib/swift" "$work/stage"
    done
    resource="$work/resource"
    mkdir -p "$resource"
    ln -s "$work/stage" "$resource/macosx"
    ln -s "$work/stage/shims" "$resource/shims"
    ln -s ${swiftToolchain}/lib/swift/clang "$resource/clang"
    ln -s ${swiftSrc}/apinotes "$resource/apinotes"
    printf '%s\n' 'extern module SwiftShims "shims/module.modulemap"' 'extern module _SwiftConcurrencyShims "shims/module.modulemap"' 'extern module SwiftOverlayShims "shims/module.modulemap"' > "$resource/module.modulemap"

    # Generate assigned-number definitions for the host before passing a Darwin
    # resource directory to the target Swift compiler. The generator and its
    # metadata come from the pinned dependency snapshot.
    export SWIFTPM_ENABLE_MACROS=0
    export SWIFTPM_ENABLE_PLUGINS=1
    export SWIFTCI_USE_LOCAL_DEPS=1
    export SWIFTPM_MODULECACHE_OVERRIDE="$work/module-cache"
    export BLUETOOTHD_VENDOR_PATH="$PWD/vendor"
    host_args=(--package-path "$BLUETOOTHD_VENDOR_PATH/Bluetooth" --scratch-path "$work/generator" --cache-path "$work/cache" --config-path "$work/config" --security-path "$work/security" --disable-sandbox --build-system native)
    swift build "''${host_args[@]}" --product GenerateBluetooth -j "$jobs"
    generator="$(swift build "''${host_args[@]}" --show-bin-path)/GenerateBluetooth"
    generated="$BLUETOOTHD_VENDOR_PATH/Bluetooth/Sources/Bluetooth/Generated"
    mkdir -p "$generated"
    "$generator" companyIdentifier "$generated/CompanyIdentifiers.swift"
    "$generator" companyIdentifierMetadata "$generated/CompanyIdentifierNames.swift"
    "$generator" unitIdentifier "$generated/UnitIdentifiers.swift"
    for category in Service Characteristic Descriptor Member Declaration; do
      "$generator" uuid "$category" "$generated/''${category}UUID.swift"
    done
    "$generator" uuidMetadata "$generated/BluetoothUUIDMetadataNames.swift"
    export SWIFTPM_ENABLE_PLUGINS=0

    # SwiftPM uses the existing target sysroot and runtime, while CMake stages
    # the two executables and launch configuration into the package output.
    build_flags="--disable-sandbox;--build-system;native;--cache-path;$work/cache;--config-path;$work/config;--security-path;$work/security;-j;$jobs"
    build_flags="$build_flags;-Xswiftc;-resource-dir;-Xswiftc;$resource;-Xswiftc;-ld-path=${nativeLd}/bin/ld"
    build_flags="$build_flags;-Xswiftc;-I;-Xswiftc;$work/stage;-Xswiftc;-I;-Xswiftc;$work/stage/_FoundationCShims;-Xswiftc;-L;-Xswiftc;$work/stage"
    build_flags="$build_flags;-Xswiftc;-F;-Xswiftc;${swiftFoundationOverlay}/System/Library/Frameworks;-Xswiftc;-F;-Xswiftc;${cryptokit}/System/Library/Frameworks"
    build_flags="$build_flags;-Xcc;-U__OPTIMIZE__;-Xlinker;-rpath;-Xlinker;/usr/lib/swift"
    cmake -S bluetoothd -B "$work/build" \
      -DCMAKE_BUILD_TYPE=Release -DBLUETOOTHD_PURE_DARWIN=ON \
      -DBLUETOOTHD_SWIFT_TARGET=${arch}-apple-macosx26.5 \
      -DBLUETOOTHD_SDK_PATH="$work/MacOSX14.5.sdk" \
      -DBLUETOOTHD_SWIFT_FLAGS="$build_flags"
    cmake --build "$work/build"
    bash ${./build-corebluetooth.sh} \
      ${frameworks} ${platformSource} "$BLUETOOTHD_VENDOR_PATH" "$work/corebluetooth" \
      ${arch}-apple-macosx26.5 "$work/MacOSX14.5.sdk" "$resource" "$work/stage" \
      ${nativeLd}/bin/ld "$jobs" \
      ${swiftFoundationOverlay}/System/Library/Frameworks
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    cmake --install "$work/build" --prefix "$out"
    ldid -Sbluetoothd/Resources/bluetoothd.entitlements "$out/usr/sbin/bluetoothd"
    ldid -S "$out/usr/bin/btutil"
    mkdir -p "$out/System/Library/Frameworks" "$out/System/Library/PrivateFrameworks"
    cp -a "$work/corebluetooth/frameworks/CoreBluetooth.framework" "$out/System/Library/Frameworks/"
    cp -a "$work/corebluetooth/frameworks/CoreBluetoothPrivate.framework" "$out/System/Library/PrivateFrameworks/"
    ldid -S "$out/System/Library/Frameworks/CoreBluetooth.framework/Versions/A/CoreBluetooth"
    ldid -S "$out/System/Library/PrivateFrameworks/CoreBluetoothPrivate.framework/Versions/A/CoreBluetoothPrivate"
    install -Dm644 ${frameworks}/LICENSE "$out/usr/share/doc/bluetoothd/LICENSE.frameworks"
    install -Dm755 ${platform}/usr/lib/libTunkiPlatform.dylib "$out/usr/lib/libTunkiPlatform.dylib"
    install -Dm644 ${platform}/usr/share/doc/bluetooth-platform/LICENSE "$out/usr/share/doc/bluetooth-platform/LICENSE"
    install -Dm644 LICENSE "$out/usr/share/doc/bluetoothd/LICENSE"
    install -Dm644 vendor/Bluetooth/LICENSE "$out/usr/share/doc/bluetoothd/LICENSE.bluetooth"
    install -Dm644 vendor/swift-crypto/LICENSE.txt "$out/usr/share/doc/bluetoothd/LICENSE.crypto"
    install -Dm644 vendor/swift-crypto/NOTICE.txt "$out/usr/share/doc/bluetoothd/NOTICE.crypto"
    install -Dm644 vendor/swift-asn1/LICENSE.txt "$out/usr/share/doc/bluetoothd/LICENSE.asn1"
    install -Dm644 vendor/swift-asn1/NOTICE.txt "$out/usr/share/doc/bluetoothd/NOTICE.asn1"
    install -Dm644 vendor/swift-system/LICENSE.txt "$out/usr/share/doc/bluetoothd/LICENSE.system"
    install -Dm644 vendor/socket/LICENSE "$out/usr/share/doc/bluetoothd/LICENSE.socket"
    runHook postInstall
  '';

  meta = {
    description = "Userspace Bluetooth LE host daemon and command-line utility";
    license = [ lib.licenses.mit lib.licenses.asl20 ];
    platforms = lib.platforms.linux;
  };
}
