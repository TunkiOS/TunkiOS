# dbus from PureSwift/DBus at 0.3.3, as PureDarwin frameworks and libraries.
# Written by scripts/gen-swift-package-recipes.py from the package's manifest: regenerate it rather than editing it.
{ mkSwiftPackage, fetchFromGitHub, socket }:

mkSwiftPackage {
  pname = "dbus";
  version = "0.3.3";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "DBus";
    rev = "4adea5311a3a10b502674ad7fa11fa5666f408ae";
    hash = "sha256-nppdb7EKaZa5/Ta0mG6067h/rLLEGc13Aua41+GLEm8=";
  };
  swiftDependencies = [ socket ];
  cLibraries = [  ];
  spec = {
    package = "dbus";
    modules = [
      {
        name = "DBus";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "Socket" ];
        swiftVersion = "6";
      }
      {
        name = "BlueZ";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "DBus" ];
        swiftVersion = "6";
      }
      {
        name = "NetworkManager";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "DBus" ];
        swiftVersion = "6";
      }
      {
        name = "UPower";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "DBus" ];
        swiftVersion = "6";
      }
      {
        name = "Login1";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "DBus" ];
        swiftVersion = "6";
      }
      {
        name = "ScreenSaver";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "DBus" ];
        swiftVersion = "6";
      }
      {
        name = "Avahi";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "DBus" ];
        swiftVersion = "6";
      }
      {
        name = "SecretService";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "DBus" ];
        swiftVersion = "6";
      }
      {
        name = "DesktopNotifications";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "DBus" ];
        swiftVersion = "6";
      }
      {
        name = "StatusNotifier";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "DBus" ];
        swiftVersion = "6";
      }
      {
        name = "FreedesktopPortal";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "DBus" ];
        swiftVersion = "6";
      }
      {
        name = "MPRIS";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "DBus" ];
        swiftVersion = "6";
      }
      {
        name = "Polkit";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "DBus" ];
        swiftVersion = "6";
      }
      {
        name = "UDisks2";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "DBus" ];
        swiftVersion = "6";
      }
      {
        name = "GeoClue2";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "DBus" ];
        swiftVersion = "6";
      }
      {
        name = "Neard";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "DBus" ];
        swiftVersion = "6";
      }
      {
        name = "SensorProxy";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "DBus" ];
        swiftVersion = "6";
      }
      {
        name = "PowerProfiles";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "DBus" ];
        swiftVersion = "6";
      }
      {
        name = "EvolutionDataServer";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "DBus" ];
        swiftVersion = "6";
      }
    ];
  };
}
