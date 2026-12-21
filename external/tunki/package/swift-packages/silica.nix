# silica from PureSwift/Silica at unstable-dacc9d55f1, as PureDarwin frameworks and libraries.
# Written by scripts/gen-swift-package-recipes.py from the package's manifest: regenerate it rather than editing it.
{ mkSwiftPackage, fetchFromGitHub, cairo, fontconfig }:

mkSwiftPackage {
  pname = "silica";
  version = "unstable-dacc9d55f1";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "Silica";
    rev = "dacc9d55f15087e8aea549b0d385fddfdf0e70fc";
    hash = "sha256-YEaP6q0/xXXYkGtk89XegiSsldlKqQNJXGo40tk2ea0=";
  };
  swiftDependencies = [ cairo fontconfig ];
  cLibraries = [  ];
  spec = {
    package = "silica";
    modules = [
      {
        name = "Silica";
        kind = "swift";
        platforms = [ "target" ];
        exclude = [ "CMakeLists.txt" ];
        swiftVersion = "6";
        swiftDefines = [ "Cairo" "Quartz" ];
      }
      {
        name = "SilicaCairo";
        kind = "swift";
        platforms = [ "target" ];
        exclude = [ "CMakeLists.txt" ];
        deps = [ "Silica" "Cairo" "FontConfig" ];
        swiftVersion = "6";
        swiftDefines = [ "Cairo" "Quartz" ];
      }
      {
        name = "SilicaQuartz";
        kind = "swift";
        platforms = [ "target" ];
        exclude = [ "CMakeLists.txt" ];
        deps = [ "Silica" ];
        swiftVersion = "6";
        swiftDefines = [ "Cairo" "Quartz" ];
      }
      {
        name = "Silica3DS";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "Silica" ];
        swiftVersion = "6";
        swiftDefines = [ "Cairo" "Quartz" ];
      }
      {
        name = "SilicaWeb";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "Silica" ];
        swiftVersion = "6";
        swiftDefines = [ "Cairo" "Quartz" ];
      }
      {
        name = "CSilicaCoreGraphics";
        kind = "c";
        platforms = [ "target" ];
        exclude = [ "CMakeLists.txt" "CoreGraphics.modulemap" ];
        hasLibrary = true;
        cDefines = [ "Cairo" "Quartz" ];
      }
      {
        name = "SilicaCoreGraphicsABI";
        kind = "swift";
        platforms = [ "target" ];
        exclude = [ "CMakeLists.txt" ];
        deps = [ "Silica" "CSilicaCoreGraphics" ];
        swiftVersion = "6";
        swiftDefines = [ "Cairo" "Quartz" ];
      }
      {
        name = "SilicaTestSupport";
        kind = "swift";
        platforms = [ "target" ];
        path = "Tests/SilicaTestSupport";
        deps = [ "Silica" ];
        swiftVersion = "6";
        swiftDefines = [ "Cairo" "Quartz" ];
      }
    ];
  };
}
