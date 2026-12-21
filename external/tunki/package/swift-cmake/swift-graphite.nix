# swift-graphite: Graphite's modules, with FreeType text.
{ mkSwiftCMakePackage, fetchFromGitHub, swift-system, swift-freetype }:

mkSwiftCMakePackage {
  pname = "swift-graphite";
  version = "unstable-c37e7a4b14";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "Graphite";
    rev = "c37e7a4b1487667e8946e5b918dde5e6aa08104b";
    hash = "sha256-KYLcv/ERc2j+p02a2voHv9WRvI9cu4+xB1tcPXaDpa8=";
  };
  swiftDependencies = [ swift-system swift-freetype ];
  cIncludeDirs = [ "freetype2" ];
  cmakeFlags = [
    "-DGRAPHITE_FREETYPE=ON"
    "-DGRAPHITE_BUILD_CACAO=OFF"
    "-DGRAPHITE_BUILD_QUICKDRAW=OFF"
  ];
}
