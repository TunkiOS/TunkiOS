# socket from PureSwift/Socket at 0.7.0, as PureDarwin frameworks and libraries.
# Written by scripts/gen-swift-package-recipes.py from the package's manifest: regenerate it rather than editing it.
{ mkSwiftPackage, fetchFromGitHub, swift-system }:

mkSwiftPackage {
  pname = "socket";
  version = "0.7.0";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "Socket";
    rev = "5f74e4d29c614911dcba497cc049e0c7a05a198d";
    hash = "sha256-8xg9+C565SPwvmTrciVgOUPJ9CZ5fYJqD1IIgwU5C5M=";
  };
  swiftDependencies = [ swift-system ];
  cLibraries = [  ];
  spec = {
    package = "socket";
    modules = [
      {
        name = "Socket";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "CSocket" "SystemPackage" ];
        swiftVersion = "6";
      }
      {
        name = "CSocket";
        kind = "c";
        platforms = [ "target" ];
        hasLibrary = true;
        cDefines = [ ];
      }
    ];
  };
}
