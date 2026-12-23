# swift-scene: SceneKit, RealityKit and the scene modules, without SDL.
{ mkSwiftCMakePackage, fetchFromGitHub, swift-png, swift-jpeg, swift-binary-parsing, swift-math, swift-argument-parser, swift-freetype, swift-fontconfig }:

mkSwiftCMakePackage {
  pname = "swift-scene";
  version = "unstable-a22d979ddf";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "swift-scene";
    rev = "a22d979ddff726ed518e5251a386d641618d2a5a";
    hash = "sha256-T+7cwqg7nfI9ZZu3L8+QFVPlImFISRnT/tJMLP/zfUs=";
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
