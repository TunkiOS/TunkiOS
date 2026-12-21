# swift-sprite: The sprite engine, physics, formats and text, without SDL.
{ mkSwiftCMakePackage, fetchFromGitHub, swift-png, swift-freetype, swift-harfbuzz, swift-math }:

mkSwiftCMakePackage {
  pname = "swift-sprite";
  version = "unstable-39372edbce";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "swift-sprite";
    rev = "39372edbce5053d90306195d0c9fa67b74f91d63";
    hash = "sha256-p6e7zzOe5QZ+eiVp1ccF+E0En2U7GfpGshiZlSNI6ow=";
  };
  swiftDependencies = [ swift-png swift-freetype swift-harfbuzz swift-math ];
  cIncludeDirs = [ "freetype2" "harfbuzz" ];
  cmakeFlags = [
    "-DSPRITE_BUILD_SDL=OFF"
    "-DSPRITE_BUILD_VIDEO=OFF"
    "-DSPRITE_BUILD_VIEWER=OFF"
  ];
}
