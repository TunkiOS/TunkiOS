# cacao: Cacao, SwiftUI and Combine, without the SDL host.
{ mkSwiftCMakePackage, fetchFromGitHub, silica, swift-cairo, swift-fontconfig, swift-dbus }:

mkSwiftCMakePackage {
  pname = "cacao";
  version = "unstable-599c1f42a7";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "Cacao";
    rev = "599c1f42a7cd23a69a98a57652e9b46d4e28c324";
    hash = "sha256-tty8bzPe6ASqxPjY3ym5Ps9BvYs3rVp0p1MLnXexYDA=";
  };
  swiftDependencies = [ silica swift-cairo swift-fontconfig swift-dbus ];
  # cairo-ft.h includes <fontconfig/fontconfig.h>: fontconfig's include directory is the one that holds fontconfig/
  cIncludeDirs = [ "cairo" "freetype2" "fontconfig/.." ];
  # Cacao's checks for what Tunki OS's Darwin lacks, which Apple's platforms have
  swiftFlags = [ "-DTUNKIOS" ];
  cmakeFlags = [
    "-DCACAO_ENABLE_LIBRARY_EVOLUTION=OFF"
    "-DCACAO_BUILD_HOST=OFF"
    "-DCACAO_BUILD_SWIFTUI=ON"
    "-DCACAO_BUILD_MACROS=OFF"
    "-DCACAO_BUILD_DEMO=OFF"
  ];
}
