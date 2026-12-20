{ stdenv
, lib
, cmake
, ldid
, swiftToolchain
, nativeLd
, swiftSysroot
, src
, targetTriple ? "x86_64-apple-darwin20.4"
}:

let
  arch = if lib.hasPrefix "arm64" targetTriple then "arm64" else "x86_64";
in stdenv.mkDerivation {
  pname = "bluetooth-platform";
  version = "1";
  inherit src;
  nativeBuildInputs = [ cmake swiftToolchain ldid ];
  dontConfigure = true;
  dontFixup = true;
  buildPhase = ''
    runHook preBuild
    cmake -S . -B build \
      -DCMAKE_SYSTEM_NAME=Darwin -DCMAKE_SYSTEM_PROCESSOR=${arch} \
      -DCMAKE_C_COMPILER=${swiftToolchain}/bin/clang \
      -DCMAKE_C_COMPILER_TARGET=${arch}-apple-macosx26.5 \
      -DCMAKE_OSX_SYSROOT=${swiftSysroot} -DCMAKE_OSX_DEPLOYMENT_TARGET=26.5 \
      -DCMAKE_EXE_LINKER_FLAGS=-fuse-ld=${nativeLd}/bin/ld \
      -DCMAKE_SHARED_LINKER_FLAGS=-fuse-ld=${nativeLd}/bin/ld \
      -DCMAKE_INSTALL_NAME_DIR=/usr/lib -DCMAKE_BUILD_TYPE=Release \
      -DTKP_PLATFORM=Darwin -DTKP_BUILD_DARWIN=ON -DTKP_BUILD_SWIFT=OFF \
      -DTKP_DARWIN_BLUETOOTH=ON -DTKP_DARWIN_SDL=OFF \
      -DTKP_DARWIN_WIFI=OFF -DTKP_DARWIN_DESKTOP=OFF -DTKP_DARWIN_SECRETS=OFF \
      -DTKP_DARWIN_FILE_ACCESS=OFF -DTKP_DARWIN_MEDIA_LIBRARY=OFF -DTKP_BUILD_TESTS=OFF
    cmake --build build
    runHook postBuild
  '';
  installPhase = ''
    runHook preInstall
    cmake --install build --prefix "$TMPDIR/pal-stage"
    install -Dm755 "$TMPDIR/pal-stage/lib/libTunkiPlatform.dylib" "$out/usr/lib/libTunkiPlatform.dylib"
    ldid -S "$out/usr/lib/libTunkiPlatform.dylib"
    install -Dm644 LICENSE "$out/usr/share/doc/bluetooth-platform/LICENSE"
    runHook postInstall
  '';
  meta = {
    description = "Bluetooth-enabled Darwin platform provider for the validation image";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
  };
}
