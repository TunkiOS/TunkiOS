# swift-png from PureSwift/swift-png at unstable-59e66bbb75, as PureDarwin frameworks and libraries.
# Written by scripts/gen-swift-package-recipes.py from the package's manifest: regenerate it rather than editing it.
{ mkSwiftPackage, fetchFromGitHub, swift-zlib }:

mkSwiftPackage {
  pname = "swift-png";
  version = "unstable-59e66bbb75";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "swift-png";
    rev = "59e66bbb751c0c9d192ea5cc267d7257926e4c11";
    hash = "sha256-P6xCLks7EgimAuHWncMZRtmU9A5vTOk8BOc4apq6j6c=";
  };
  swiftDependencies = [ swift-zlib ];
  cLibraries = [  ];
  spec = {
    package = "swift-png";
    modules = [
      {
        name = "CPNG";
        kind = "c";
        platforms = [ "target" ];
        path = "Sources/CPNG";
        publicHeadersPath = "include";
        hasLibrary = true;
        cDefines = [ "SystemZlib" ];
      }
      {
        name = "PNGABI";
        kind = "swift";
        platforms = [ "target" ];
        path = "Sources/PNGABI";
        deps = [ "CPNG" "PNG" ];
        swiftVersion = "6";
        swiftDefines = [ "SystemZlib" ];
      }
      {
        name = "PNG";
        kind = "swift";
        platforms = [ "target" ];
        path = "Sources/PNG";
        deps = [ "LZ77" "Zlib" "CSystemZlib" "CChecksum" ];
        swiftVersion = "6";
        swiftDefines = [ "SystemZlib" ];
      }
      {
        name = "CChecksum";
        kind = "c";
        platforms = [ "target" ];
        path = "Sources/CChecksum";
        publicHeadersPath = "include";
        hasLibrary = true;
        cDefines = [ "SystemZlib" ];
      }
      {
        name = "CSystemZlib";
        kind = "system";
        platforms = [ "target" ];
        path = "Sources/CSystemZlib";
      }
    ];
  };
}
