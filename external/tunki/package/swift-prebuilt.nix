# Libraries TunkiOS/frameworks builds on a Mac and publishes as release
# assets, installed as /usr/lib/swift. `assets` lists the tarballs of one
# release (the macOS x86_64 overlays and the standard library), each pinned by
# hash. The tarballs hold the built libswift*.dylib files at their top level.
{ stdenv, lib, fetchurl, gnutar, gzip
, version
, assets
}:

stdenv.mkDerivation {
  pname = "tunki-swift-prebuilt";
  inherit version;

  srcs = map (a: fetchurl { inherit (a) url hash; }) assets;
  sourceRoot = ".";
  unpackPhase = ''
    runHook preUnpack
    mkdir -p stage
    for s in $srcs; do
      tar -xzf "$s" -C stage
    done
    runHook postUnpack
  '';

  dontConfigure = true;
  dontBuild = true;
  dontFixup = true; # the libraries are Mach-O, not ELF

  outputs = [ "out" "dev" ];

  nativeBuildInputs = [ gnutar gzip ];

  installPhase = ''
    runHook preInstall
    mkdir -p $out/usr/lib/swift $dev/usr/lib/swift
    cp -a stage/*.dylib $out/usr/lib/swift/
    # modules for building against the libraries, where the release has any
    for m in stage/*.swiftmodule stage/*.swiftinterface; do
      [ -e "$m" ] && cp -a "$m" $dev/usr/lib/swift/
    done
    runHook postInstall
  '';

  meta = {
    description = "Swift libraries built by TunkiOS/frameworks";
    license = lib.licenses.mit;
  };
}
