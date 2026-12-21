# swift-scene: SceneKit, RealityKit and the scene modules, without SDL.
{ mkSwiftCMakePackage, fetchFromGitHub, swift-png, swift-jpeg, swift-binary-parsing, swift-math, swift-argument-parser, swift-freetype, swift-fontconfig }:

mkSwiftCMakePackage {
  pname = "swift-scene";
  version = "unstable-e9cc50235c";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "swift-scene";
    rev = "e9cc50235c6770ca8ac7efc1f4195b34d6098dca";
    hash = "sha256-ndhUUGCHH5KhiONgOrl5qwzJz0F3VLxQOwCzG7E8IPM=";
  };
  swiftDependencies = [ swift-png swift-jpeg swift-binary-parsing swift-math swift-argument-parser swift-freetype swift-fontconfig ];
  cIncludeDirs = [ "freetype2" ];
  cmakeFlags = [
    "-DSCENE_BUILD_PHYSICS=ON"
    "-DSCENE_BUILD_SDL=OFF"
    "-DSCENE_BUILD_TEXT=ON"
    "-DSCENE_BUILD_TOOLS=OFF"
    "-DSCENE_BUILD_QUICKDRAW3D=OFF"
  ];
}
