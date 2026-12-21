# swift-hardware from PureSwift/swift-hardware at unstable-fd5ff5397a, as PureDarwin frameworks and libraries.
# Written by scripts/gen-swift-package-recipes.py from the package's manifest: regenerate it rather than editing it.
{ mkSwiftPackage, fetchFromGitHub, dbus, swift-system }:

mkSwiftPackage {
  pname = "swift-hardware";
  version = "unstable-fd5ff5397a";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "swift-hardware";
    rev = "fd5ff5397ad19b48dad179d141cc28633ab7a75c";
    hash = "sha256-I4B1P9YHsz8qufBTMAUVEgpnIKuuVv+4Z+dCFXYEcR0=";
  };
  swiftDependencies = [ dbus swift-system ];
  cLibraries = [  ];
  spec = {
    package = "swift-hardware";
    modules = [
      {
        name = "CHardwareVolumes";
        kind = "c";
        platforms = [ "target" ];
        hasLibrary = true;
        cDefines = [ ];
      }
      {
        name = "HardwareKit";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "CHardwareVolumes" "SystemPackage" ];
        swiftVersion = "6";
        experimentalFeatures = [ "StrictConcurrency" ];
      }
      {
        name = "HardwareKitDBus";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "HardwareKit" "SystemPackage" "DBus" "UPower" "Login1" "ScreenSaver" ];
        swiftVersion = "6";
        experimentalFeatures = [ "StrictConcurrency" ];
      }
    ];
  };
}
