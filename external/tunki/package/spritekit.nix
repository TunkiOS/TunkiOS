# SpriteKit.framework and SpriteKitPrivate.framework from the frameworks
# repository: SpriteKit's Objective-C interface implemented in Swift over
# swift-sprite, in place of the base's SpriteKit, which draws nothing.
# swift-sprite's libraries come from its recipe, in /usr/lib/swift.
{ stdenv
, lib
, fetchFromGitHub
, ldid
, swiftToolchain
, swiftHostXML
, nativeLd
, swiftRuntime
, swiftSupplemental
, swiftFoundation
, swiftFoundationOverlay
, swiftSysroot
, frameworks
, swiftSprite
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
  # swift-sprite and the packages it imports, laid out as one tree.
  spritePackages = [ swiftSprite ] ++ swiftSprite.passthru.allSwiftDependencies;
in
stdenv.mkDerivation {
  pname = "puredarwin-spritekit";
  version = "1";
  src = frameworks;
  nativeBuildInputs = [ swiftToolchain ldid ];
  dontConfigure = true;
  dontFixup = true;

  buildPhase = ''
    runHook preBuild
    # The Linux toolchain uses libxml2.so.2, older than the pinned Nixpkgs default.
    export LD_LIBRARY_PATH="${lib.makeLibraryPath [ swiftHostXML ]}''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
    work=$TMPDIR/spritekit-build
    mkdir -p $work/stage $work/packages $work/cache $work/module-cache
    export XDG_CACHE_HOME=$work/cache
    export CLANG_MODULE_CACHE_PATH=$work/module-cache
    ln -s ${swiftSysroot} $work/MacOSX14.5.sdk
    for package in ${swiftRuntime.dev} ${swiftRuntime} ${swiftSupplemental.dev} ${swiftSupplemental} ${swiftFoundation.dev} ${swiftFoundation} ${swiftFoundationOverlay.dev} ${swiftFoundationOverlay}; do
      cp -rT --no-preserve=mode $package/usr/lib/swift $work/stage
    done
    for package in ${lib.concatMapStringsSep " " (p: "${p.dev}") spritePackages}; do
      cp -rT --no-preserve=mode $package/usr/lib/swift $work/packages
    done
    resource=$work/resource
    mkdir -p $resource
    ln -s $work/stage $resource/macosx
    ln -s $work/stage/shims $resource/shims
    ln -s ${swiftToolchain}/lib/swift/clang $resource/clang
    ln -s ${swiftSrc}/apinotes $resource/apinotes
    printf '%s\n' 'extern module SwiftShims "shims/module.modulemap"' 'extern module _SwiftConcurrencyShims "shims/module.modulemap"' 'extern module SwiftOverlayShims "shims/module.modulemap"' > $resource/module.modulemap
    export PATH=${swiftToolchain}/bin:$PATH
    bash ${./build-spritekit.sh} . $work/packages $work ${arch}-apple-macosx26.5 \
      $work/MacOSX14.5.sdk $resource $work/stage ${nativeLd}/bin/ld
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out/System/Library/Frameworks $out/System/Library/PrivateFrameworks
    cp -a $work/frameworks/SpriteKit.framework $out/System/Library/Frameworks/
    cp -a $work/frameworks/SpriteKitPrivate.framework $out/System/Library/PrivateFrameworks/
    ldid -S $out/System/Library/Frameworks/SpriteKit.framework/Versions/A/SpriteKit
    ldid -S $out/System/Library/PrivateFrameworks/SpriteKitPrivate.framework/Versions/A/SpriteKitPrivate
    install -Dm644 LICENSE $out/usr/share/doc/spritekit/LICENSE
    runHook postInstall
  '';

  meta = {
    description = "SpriteKit for PureDarwin, implemented over swift-sprite";
    platforms = lib.platforms.linux;
  };
}
