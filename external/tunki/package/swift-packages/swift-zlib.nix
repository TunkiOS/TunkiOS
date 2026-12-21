# swift-zlib from PureSwift/swift-zlib at 1.0.8, as PureDarwin frameworks and libraries.
# Written by scripts/gen-swift-package-recipes.py from the package's manifest: regenerate it rather than editing it.
{ mkSwiftPackage, fetchFromGitHub }:

mkSwiftPackage {
  pname = "swift-zlib";
  version = "1.0.8";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "swift-zlib";
    rev = "a937e711592ad4c59675cca92e2b6dab5b1dc187";
    hash = "sha256-ofYc6C06LOTX+aoxhMfLZxpF++1tlRWVlcHSuop5M0o=";
  };
  swiftDependencies = [  ];
  cLibraries = [  ];
  spec = {
    package = "swift-zlib";
    modules = [
      {
        name = "LZ77";
        kind = "swift";
        platforms = [ "target" ];
        path = "Sources/LZ77";
        swiftVersion = "6";
      }
      {
        name = "Zlib";
        kind = "swift";
        platforms = [ "target" ];
        path = "Sources/Zlib";
        deps = [ "LZ77" ];
        swiftVersion = "6";
      }
      {
        name = "GZip";
        kind = "swift";
        platforms = [ "target" ];
        path = "Sources/GZip";
        deps = [ "LZ77" ];
        swiftVersion = "6";
      }
      {
        name = "CZlib";
        kind = "c";
        platforms = [ "target" ];
        path = "Sources/CZlib";
        publicHeadersPath = "include";
        hasLibrary = true;
        cDefines = [ ];
      }
      {
        name = "ZlibABI";
        kind = "swift";
        platforms = [ "target" ];
        path = "Sources/ZlibABI";
        deps = [ "CZlib" "Zlib" "GZip" ];
        swiftVersion = "6";
      }
    ];
  };
}
