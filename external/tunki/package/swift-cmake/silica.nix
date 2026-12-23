# silica: Silica and SilicaCairo.
{ mkSwiftCMakePackage, fetchFromGitHub, swift-cairo, swift-fontconfig }:

mkSwiftCMakePackage {
  pname = "silica";
  version = "unstable-0f3176fcf9";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "Silica";
    rev = "0f3176fcf9b7c5cc8472feee68c3e46fb4bc0cb3";
    hash = "sha256-+w1oSh7XDtuqw9Q/xKD8I7mm3UCWQqabwq3LtCyIrOw=";
  };
  swiftDependencies = [ swift-cairo swift-fontconfig ];
  # cairo-ft.h includes <fontconfig/fontconfig.h>: fontconfig's include directory is the one that holds fontconfig/
  cIncludeDirs = [ "cairo" "freetype2" "fontconfig/.." ];
  cmakeFlags = [
    "-DSILICA_BUILD_CAIRO=ON"
    "-DSILICA_ENABLE_LIBRARY_EVOLUTION=OFF"
    "-DSILICA_BUILD_COREGRAPHICS=OFF"
  ];
}
