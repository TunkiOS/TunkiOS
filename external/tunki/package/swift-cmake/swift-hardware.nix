# swift-hardware: HardwareKit and HardwareKitDBus.
{ mkSwiftCMakePackage, fetchFromGitHub, swift-netlink, swift-dbus }:

mkSwiftCMakePackage {
  pname = "swift-hardware";
  version = "unstable-88aa9a3eea";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "swift-hardware";
    rev = "88aa9a3eeabdb4e81d5fd93f8bb64ce7e2fa40ec";
    hash = "sha256-/cyqnjUo4l0A1ykhc7pudprKO/HkW6m1pOLNLsGvKR8=";
  };
  swiftDependencies = [ swift-netlink swift-dbus ];
}
