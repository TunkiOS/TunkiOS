# swift-text from PureSwift/swift-text at unstable-6e55e10ed7, as PureDarwin frameworks and libraries.
# Written by scripts/gen-swift-package-recipes.py from the package's manifest: regenerate it rather than editing it.
{ mkSwiftPackage, fetchFromGitHub, fontconfig, swift-freetype, swift-harfbuzz }:

mkSwiftPackage {
  pname = "swift-text";
  version = "unstable-6e55e10ed7";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "swift-text";
    rev = "6e55e10ed78cc4822d687dcef8ace2b6b5af5dd1";
    hash = "sha256-dXoEKKGyJIiinBCelBthEZM1FnvA3w/tOD1nY0QnYl0=";
  };
  swiftDependencies = [ fontconfig swift-freetype swift-harfbuzz ];
  cLibraries = [  ];
  spec = {
    package = "swift-text";
    modules = [
      {
        name = "SwiftText";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "HarfBuzzSwift" "FreeTypeSwift" "FontConfig" ];
        swiftVersion = "6";
      }
    ];
  };
}
