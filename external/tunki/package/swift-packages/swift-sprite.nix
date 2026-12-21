# swift-sprite from PureSwift/swift-sprite at unstable-e1d1ab14ff, as PureDarwin frameworks and libraries.
# Written by scripts/gen-swift-package-recipes.py from the package's manifest: regenerate it rather than editing it.
{ mkSwiftPackage, fetchFromGitHub, swift-freetype, swift-harfbuzz, swift-math, swift-png }:

mkSwiftPackage {
  pname = "swift-sprite";
  version = "unstable-e1d1ab14ff";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "swift-sprite";
    rev = "e1d1ab14ffedbd812c626154c34c45e03471be3d";
    hash = "sha256-gEjPQkb05tKqws28ajt7N+0oEjpi0vbZGJ0D1AKrHQ8=";
  };
  swiftDependencies = [ swift-freetype swift-harfbuzz swift-math swift-png ];
  cLibraries = [  ];
  spec = {
    package = "swift-sprite";
    modules = [
      {
        name = "Physics2D";
        kind = "swift";
        platforms = [ "target" ];
        exclude = [ "PHASES.md" ];
        swiftVersion = "6";
        upcomingFeatures = [ "ApproachableConcurrency" ];
      }
      {
        name = "SpriteCore";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "SwiftMath" ];
        swiftVersion = "6";
        upcomingFeatures = [ "ApproachableConcurrency" ];
      }
      {
        name = "SpritePhysics";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "SwiftMath" "SpriteCore" "Physics2D" ];
        swiftVersion = "6";
        upcomingFeatures = [ "ApproachableConcurrency" ];
      }
      {
        name = "SpriteGraph";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "SwiftMath" "SpriteCore" "SpritePhysics" ];
        swiftVersion = "6";
        upcomingFeatures = [ "ApproachableConcurrency" ];
        defaultIsolation = "MainActor";
      }
      {
        name = "SpriteScene";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "SwiftMath" "SpriteCore" "SpriteGraph" "SpritePhysics" ];
        swiftVersion = "6";
        upcomingFeatures = [ "ApproachableConcurrency" ];
        defaultIsolation = "MainActor";
      }
      {
        name = "SpriteFormats";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "SpriteCore" "SpriteGraph" "SpritePhysics" "SpriteScene" "PNG" ];
        swiftVersion = "6";
        upcomingFeatures = [ "ApproachableConcurrency" ];
      }
      {
        name = "SpriteText";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "SpriteCore" "SpriteGraph" "FreeTypeSwift" "HarfBuzzSwift" ];
        swiftVersion = "6";
        upcomingFeatures = [ "ApproachableConcurrency" ];
      }
      {
        name = "SpriteGLSL";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "SwiftMath" "SpriteCore" ];
        swiftVersion = "6";
        upcomingFeatures = [ "ApproachableConcurrency" ];
      }
    ];
  };
}
