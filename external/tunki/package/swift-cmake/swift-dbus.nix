# swift-dbus: DBus and the freedesktop.org service clients.
{ mkSwiftCMakePackage, fetchFromGitHub, swift-socket }:

mkSwiftCMakePackage {
  pname = "swift-dbus";
  version = "unstable-451dffdb28";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "DBus";
    rev = "451dffdb2828d73c2e619c5e9bb1d8794f18fbc9";
    hash = "sha256-sKct5MN5FCkSoB6Dsf+AkTGcRfKF//74YnerhTEKMLc=";
  };
  swiftDependencies = [ swift-socket ];
}
