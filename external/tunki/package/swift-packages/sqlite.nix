# sqlite from PureSwift/SQLite at 0.2.3, as PureDarwin frameworks and libraries.
# Written by scripts/gen-swift-package-recipes.py from the package's manifest: regenerate it rather than editing it.
{ mkSwiftPackage, fetchFromGitHub }:

mkSwiftPackage {
  pname = "sqlite";
  version = "0.2.3";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "SQLite";
    rev = "eeda9e63ca3d2068cdaa8a6799952b280ac6c29b";
    hash = "sha256-CYO/1RgAvlRzt2mFn3FLqDHAFSf7ADwZoIflicxSb5w=";
  };
  swiftDependencies = [  ];
  cLibraries = [  ];
  spec = {
    package = "sqlite";
    modules = [
      {
        name = "SQLite";
        kind = "swift";
        platforms = [ "target" ];
        swiftVersion = "6";
      }
    ];
  };
}
