# swift-freetype from PureSwift/swift-freetype at unstable-b4a2355aad, as PureDarwin frameworks and libraries.
# Written by scripts/gen-swift-package-recipes.py from the package's manifest: regenerate it rather than editing it.
{ mkSwiftPackage, fetchFromGitHub, c }:

mkSwiftPackage {
  pname = "swift-freetype";
  version = "unstable-b4a2355aad";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "swift-freetype";
    rev = "b4a2355aad92042f457057ce38d50108ea395939";
    hash = "sha256-EatNAn8EHVPE/t+qfs4aNHcdi/FwSdpUnhOkY4a81jQ=";
  };
  swiftDependencies = [  ];
  cLibraries = [ c.freetype2 ];
  spec = {
    package = "swift-freetype";
    modules = [
      {
        name = "CFreeType";
        kind = "system";
        platforms = [ "target" ];
        pkgConfig = "freetype2";
      }
      {
        name = "FreeTypeSwift";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "CFreeType" ];
        swiftVersion = "6";
      }
    ];
  };
}
