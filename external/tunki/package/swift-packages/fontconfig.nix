# fontconfig from PureSwift/FontConfig at unstable-cd1f5d2f57, as PureDarwin frameworks and libraries.
# Written by scripts/gen-swift-package-recipes.py from the package's manifest: regenerate it rather than editing it.
{ mkSwiftPackage, fetchFromGitHub, c }:

mkSwiftPackage {
  pname = "fontconfig";
  version = "unstable-cd1f5d2f57";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "FontConfig";
    rev = "cd1f5d2f57e946447d4f84d33e67d64111ce3e5d";
    hash = "sha256-0qR2m+Pea3rho9loUSkf0efivBV2fZS5oUTxbliVZis=";
  };
  swiftDependencies = [  ];
  cLibraries = [ c.fontconfig ];
  spec = {
    package = "fontconfig";
    modules = [
      {
        name = "FontConfig";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "CFontConfig" ];
        swiftVersion = "6";
      }
      {
        name = "CFontConfig";
        kind = "system";
        platforms = [ "target" ];
        pkgConfig = "fontconfig";
      }
    ];
  };
}
