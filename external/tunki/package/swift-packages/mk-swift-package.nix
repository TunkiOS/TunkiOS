# mk-swift-package.nix - builds one Swift package's modules for PureDarwin with
# build.py, from the spec its recipe gives. SwiftPM is not used: like the
# base's CryptoKit and System recipes, each module is compiled with swiftc and
# clang against the PureDarwin SDK and Swift runtime. Swift modules become
# frameworks in /System/Library/Frameworks; C modules are libraries in
# /usr/lib/swift-packages with their headers in /usr/include/swift-packages.
# Macros and the generators build plugins run are built for the build machine.
{ stdenv
, lib
, fetchFromGitHub
, python3
, pkg-config
, swiftToolchain
, swiftHostXML
, swiftHostClang
, swiftHostLibc
, nativeLd
, swiftRuntime
, swiftSupplemental
, swiftFoundation
, swiftFoundationOverlay
, swiftSysroot
, targetTriple ? "x86_64-apple-darwin20.4"
  # from the package's recipe
, pname
, version
, src
  # recipes of other Swift packages whose modules this one imports
, swiftDependencies ? [ ]
  # PureDarwin C libraries the package's system library targets name
, cLibraries ? [ ]
, spec
}:

let
  arch = if lib.hasPrefix "arm64" targetTriple then "arm64" else "x86_64";
  swiftSrc = fetchFromGitHub {
    owner = "swiftlang";
    repo = "swift";
    rev = "swift-6.4.4-RELEASE";
    hash = "sha256-lfgmY0h9E0gZnEprciLF2O+Nr6HUPFrWUpLiBbQtrMw=";
  };
  specFile = builtins.toFile "${pname}-spec.json" (builtins.toJSON spec);
  devOf = p: if p ? dev then p.dev else p;
in
stdenv.mkDerivation {
  pname = "puredarwin-swift-${pname}";
  inherit version src;

  dontConfigure = true;
  dontFixup = true;
  nativeBuildInputs = [ python3 pkg-config swiftToolchain swiftHostClang ];

  buildPhase = ''
    runHook preBuild
    export HOME=$TMPDIR
    # The Linux toolchain uses libxml2.so.2, older than the pinned Nixpkgs default.
    export LD_LIBRARY_PATH="${lib.makeLibraryPath [ swiftHostXML ]}''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
    W=$TMPDIR/w
    STAGE=$W/stage
    mkdir -p $STAGE $W/cache
    export XDG_CACHE_HOME=$W/cache
    ln -s ${swiftSysroot} $W/MacOSX14.5.sdk
    for d in ${swiftRuntime.dev} ${swiftRuntime} ${swiftSupplemental.dev} ${swiftSupplemental} ${swiftFoundation.dev} ${swiftFoundation} ${swiftFoundationOverlay.dev} ${swiftFoundationOverlay}; do
      cp -rT --no-preserve=mode $d/usr/lib/swift $STAGE
    done
    RES=$W/res
    mkdir -p $RES
    ln -s $STAGE $RES/macosx
    ln -s $STAGE/shims $RES/shims
    ln -s ${swiftToolchain}/lib/swift/clang $RES/clang
    ln -s ${swiftSrc}/apinotes $RES/apinotes
    printf '%s\n' 'extern module SwiftShims "shims/module.modulemap"' 'extern module _SwiftConcurrencyShims "shims/module.modulemap"' 'extern module SwiftOverlayShims "shims/module.modulemap"' > $RES/module.modulemap

    # Macros and generator tools run on the build machine: they link against
    # its libc through the wrapped native clang, and see its headers through a
    # host-only sysroot.
    cat > $W/host-clang <<'EOF'
    #!${stdenv.shell}
    for argument in "$@"; do
      case "$argument" in
        *-apple-*) exec ${swiftToolchain}/bin/clang "$@" ;;
      esac
    done
    exec ${swiftHostClang}/bin/clang "$@" -fuse-ld=bfd
    EOF
    chmod +x $W/host-clang
    export SWIFT_DRIVER_CLANG_EXEC=$W/host-clang
    mkdir -p $W/host-sysroot/usr
    ln -s ${swiftHostLibc.dev}/include $W/host-sysroot/usr/include

    export PKG_CONFIG_PATH="${lib.concatMapStringsSep ":" (p: "${devOf p}/lib/pkgconfig:${devOf p}/share/pkgconfig") cLibraries}"

    python3 ${./build.py} --spec ${specFile} --src . --out $out --work $W/build \
      --jobs ''${NIX_BUILD_CORES:-2} \
      --swiftc ${swiftToolchain}/bin/swiftc --clang ${swiftToolchain}/bin/clang \
      --host-clang $W/host-clang --ar ${swiftToolchain}/bin/llvm-ar \
      --target ${arch}-apple-macosx26.5 --sdk $W/MacOSX14.5.sdk \
      --swift-flag=-resource-dir --swift-flag=$RES \
      --swift-flag=-ld-path=${nativeLd}/bin/ld \
      --swift-flag=-I --swift-flag=$STAGE --swift-flag=-I --swift-flag=$STAGE/_FoundationCShims \
      --swift-flag=-L --swift-flag=$STAGE \
      --swift-flag=-F --swift-flag=${swiftFoundationOverlay}/System/Library/Frameworks \
      --swift-flag=-Xcc --swift-flag=-U__OPTIMIZE__ \
      --swift-flag=-Xlinker --swift-flag=-rpath --swift-flag=-Xlinker --swift-flag=/usr/lib/swift \
      --c-flag=-Wno-everything \
      --host-swift-flag=-Xcc --host-swift-flag=--sysroot=$W/host-sysroot \
      --host-c-flag=--sysroot=$W/host-sysroot \
      ${lib.concatMapStringsSep " " (d: "--dep ${d}") swiftDependencies}
    runHook postBuild
  '';

  # build.py installs into $out as it builds.
  installPhase = "true";

  passthru = { inherit spec swiftDependencies; };

  meta = {
    description = "Swift package ${pname} for PureDarwin";
    platforms = lib.platforms.unix;
  };
}
