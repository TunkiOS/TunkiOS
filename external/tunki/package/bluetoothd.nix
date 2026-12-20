{ stdenv
, lib
, fetchFromGitHub
, cmake
, ninja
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
  nativeBuildInputs = [ cmake ninja swiftToolchain swiftHostClang ldid ];
  dontConfigure = true;
  dontFixup = true;

  buildPhase = ''
    runHook preBuild
    # The Linux host toolchain uses libxml2.so.2, whereas the
    # pinned Nixpkgs default libxml2 uses a newer SONAME.
    export LD_LIBRARY_PATH="${lib.makeLibraryPath [ swiftHostXML ]}''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
    work="$TMPDIR/bluetooth-build"
    jobs="''${NIX_BUILD_CORES:-2}"
    if [ "$jobs" -lt 1 ]; then jobs=2; fi
    mkdir -p "$work/stage" "$work/cache" "$work/module-cache"
    export XDG_CACHE_HOME="$work/cache"
    export CLANG_MODULE_CACHE_PATH="$work/module-cache"
    # The metadata generator links against Linux even in a Darwin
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
    # The native metadata generator imports Linux libc through a host-only
    # sysroot; every target module is built against the Darwin SDK below.
    mkdir -p "$work/host-sysroot/usr"
    ln -s ${swiftHostLibc.dev}/include "$work/host-sysroot/usr/include"
    chmod +x "$work/host-clang"
    export SWIFT_DRIVER_CLANG_EXEC="$work/host-clang"

    # CMake's Darwin static-library rule invokes libtool with a file list.
    cat > "$work/libtool" <<'ARCHIVE'
    #!${stdenv.shell}
    set -euo pipefail
    output=
    objects=()
    while (( $# )); do
      case "$1" in
        -static|-no_warning_for_no_symbols|-D) shift ;;
        -o) output=$2; shift 2 ;;
        -filelist)
          while IFS= read -r object; do objects+=("$object"); done < "$2"
          shift 2 ;;
        -*) echo "unsupported archive option: $1" >&2; exit 1 ;;
        *) objects+=("$1"); shift ;;
      esac
    done
    test -n "$output"
    rm -f "$output"
    exec ${swiftToolchain}/bin/llvm-ar --format=darwin rcs "$output" "''${objects[@]}"
    ARCHIVE
    chmod +x "$work/libtool"
    export PATH="$work:$PATH"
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

    # Build the daemon and public Swift dependency libraries directly through
    # CMake. The manifest and package manager are not used in this build.
    target=${arch}-apple-macosx26.5
    swift_flags="-resource-dir $resource -ld-path=${nativeLd}/bin/ld -I $work/stage -I $work/stage/_FoundationCShims -L $work/stage"
    swift_flags="$swift_flags -F ${swiftFoundationOverlay}/System/Library/Frameworks -F ${cryptokit}/System/Library/Frameworks -Xcc -U__OPTIMIZE__ -Xlinker -rpath -Xlinker /usr/lib/swift"
    cmake -S bluetoothd -B "$work/build" -G Ninja \
      -DCMAKE_SYSTEM_NAME=Darwin -DCMAKE_SYSTEM_PROCESSOR=${arch} \
      -DCMAKE_OSX_SYSROOT="$work/MacOSX14.5.sdk" -DCMAKE_OSX_DEPLOYMENT_TARGET=26.5 \
      -DCMAKE_C_COMPILER=${swiftToolchain}/bin/clang -DCMAKE_CXX_COMPILER=${swiftToolchain}/bin/clang++ \
      -DCMAKE_ASM_COMPILER=${swiftToolchain}/bin/clang -DCMAKE_Swift_COMPILER=${swiftToolchain}/bin/swiftc \
      -DCMAKE_C_COMPILER_TARGET="$target" -DCMAKE_CXX_COMPILER_TARGET="$target" \
      -DCMAKE_ASM_COMPILER_TARGET="$target" -DCMAKE_Swift_COMPILER_TARGET="$target" \
      -DCMAKE_LIBTOOL="$work/libtool" -DCMAKE_AR=${swiftToolchain}/bin/llvm-ar \
      -DCMAKE_RANLIB=${swiftToolchain}/bin/llvm-ranlib \
      -DCMAKE_TRY_COMPILE_TARGET_TYPE=STATIC_LIBRARY -DCMAKE_Swift_FLAGS="$swift_flags" \
      -DCMAKE_BUILD_TYPE=Release -DBLUETOOTHD_PURE_DARWIN=ON \
      -DBLUETOOTHD_VENDOR_PATH="$PWD/vendor" \
      -DBLUETOOTHD_HOST_SWIFT_COMPILER=${swiftToolchain}/bin/swiftc \
      "-DBLUETOOTHD_HOST_SWIFT_FLAGS=-Xcc;--sysroot=$work/host-sysroot"
    cmake --build "$work/build" --parallel "$jobs"
    bash ${./build-corebluetooth.sh} \
      ${frameworks} ${platformSource} "$work/build" "$work/corebluetooth" \
      "$target" "$work/MacOSX14.5.sdk" "$resource" "$work/stage" \
      ${nativeLd}/bin/ld \
      ${swiftFoundationOverlay}/System/Library/Frameworks
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    cmake --install "$work/build" --prefix "$out"
    ldid -Sbluetoothd/Resources/bluetoothd.entitlements "$out/usr/sbin/bluetoothd"
    ldid -S "$out/usr/bin/btutil"
    for library in "$out/usr/lib/"*.dylib; do ldid -S "$library"; done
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
