# Packages this tree builds in place of the base's, for the x86_64 target.
# Each entry takes the finished package set, so it can use any other package.
{ lib, pkgs }:
self:
let
  frameworks = ./frameworks;

  # The release of TunkiOS/frameworks to install. Bump the version and the
  # hashes together: `sha256sum` of each asset is in the release's SHA256SUMS.
  release = rec {
    version = "0.0.0";
    base = "https://github.com/TunkiOS/frameworks/releases/download/v${version}";
    assets = [
      { url = "${base}/swift-stdlib-macosx-x86_64.tar.gz"; hash = lib.fakeHash; }
      { url = "${base}/swift-overlays-macos-x86_64.tar.gz"; hash = lib.fakeHash; }
    ];
  };

  swiftPrebuilt = self.callPackage ./package/swift-prebuilt.nix {
    inherit (release) version assets;
  };
in
{
  # The Swift standard library and overlays, from a frameworks release in
  # place of the base's own build. Foundation, CoreFoundation and libobjc
  # stay the base's. Enable one name at a time, then rebuild.
  # swiftRuntime = swiftPrebuilt;

  # swiftui = self.callPackage ./package/swiftui.nix { src = frameworks + "/SwiftUI"; };
}
