# swift-scene: SceneKit, RealityKit and the scene modules, without SDL.
{ mkSwiftCMakePackage, fetchFromGitHub, swift-png, swift-jpeg, swift-binary-parsing, swift-math, swift-argument-parser, swift-freetype, swift-fontconfig }:

mkSwiftCMakePackage {
  pname = "swift-scene";
  version = "unstable-72b9d947a1";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "swift-scene";
    rev = "72b9d947a193d7925f82f14df571e52fa489aa4a";
    hash = "sha256-6fGYWQ+/TN4/h6e4bST9p1Hpuf3rT0p1GJ+Q8aQbXNg=";
  };
  swiftDependencies = [ swift-png swift-jpeg swift-binary-parsing swift-math swift-argument-parser swift-freetype swift-fontconfig ];
  # FontConfig.h includes <fontconfig/fontconfig.h>: fontconfig's include directory is the one that holds fontconfig/
  cIncludeDirs = [ "freetype2" "fontconfig/.." ];
  # SceneSCN's animations are QuartzCore's, and its geometry CoreGraphics', where the system has them
  systemFrameworks = true;
  cmakeFlags = [
    "-DSCENE_BUILD_PHYSICS=ON"
    "-DSCENE_BUILD_SDL=OFF"
    "-DSCENE_BUILD_TEXT=ON"
    "-DSCENE_BUILD_TOOLS=OFF"
    "-DSCENE_BUILD_QUICKDRAW3D=OFF"
  ];
}
