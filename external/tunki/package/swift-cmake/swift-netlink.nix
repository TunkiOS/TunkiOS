# swift-netlink: Netlink, NetlinkGeneric and Netlink80211.
{ mkSwiftCMakePackage, fetchFromGitHub, swift-socket }:

mkSwiftCMakePackage {
  pname = "swift-netlink";
  version = "unstable-aeb305e6cc";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "Netlink";
    rev = "aeb305e6cc6092a020593201b1d2d5838bd51aa4";
    hash = "sha256-zRWA/M1NLYXNGCmbvYJChJuidAOaFNCWPnt0oUnr+wM=";
  };
  swiftDependencies = [ swift-socket ];
}
