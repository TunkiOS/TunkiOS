# cacao: Cacao, SwiftUI and Combine, without the SDL host.
{ mkSwiftCMakePackage, fetchFromGitHub, silica, swift-cairo, swift-fontconfig, swift-dbus }:

mkSwiftCMakePackage {
  pname = "cacao";
  version = "unstable-9008c20222";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "Cacao";
    rev = "9008c20222830d72f16a99cebd60a5d0fd606592";
    hash = "sha256-bcw0dZCSJPDd9whLQ5D1ILYyRIjL/Sv2CER0fARFtkc=";
  };
  swiftDependencies = [ silica swift-cairo swift-fontconfig swift-dbus ];
  # cairo-ft.h includes <fontconfig/fontconfig.h>: fontconfig's include directory is the one that holds fontconfig/
  cIncludeDirs = [ "cairo" "freetype2" "fontconfig/.." ];
  cmakeFlags = [
    "-DCACAO_ENABLE_LIBRARY_EVOLUTION=OFF"
    "-DCACAO_BUILD_HOST=OFF"
    "-DCACAO_BUILD_SWIFTUI=ON"
    "-DCACAO_BUILD_MACROS=OFF"
    "-DCACAO_BUILD_DEMO=OFF"
  ];
}
