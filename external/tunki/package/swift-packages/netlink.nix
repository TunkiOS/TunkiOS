# netlink from PureSwift/Netlink at 1.3.4, as PureDarwin frameworks and libraries.
# Written by scripts/gen-swift-package-recipes.py from the package's manifest: regenerate it rather than editing it.
{ mkSwiftPackage, fetchFromGitHub, socket }:

mkSwiftPackage {
  pname = "netlink";
  version = "1.3.4";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "Netlink";
    rev = "aeb305e6cc6092a020593201b1d2d5838bd51aa4";
    hash = "sha256-zRWA/M1NLYXNGCmbvYJChJuidAOaFNCWPnt0oUnr+wM=";
  };
  swiftDependencies = [ socket ];
  cLibraries = [  ];
  spec = {
    package = "netlink";
    modules = [
      {
        name = "Netlink";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "CNetlink" "Socket" ];
        swiftVersion = "6";
      }
      {
        name = "CNetlink";
        kind = "c";
        platforms = [ "target" ];
        hasLibrary = true;
        cDefines = [ ];
      }
      {
        name = "NetlinkGeneric";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "Netlink" ];
        swiftVersion = "6";
      }
      {
        name = "Netlink80211";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "Netlink" "NetlinkGeneric" ];
        swiftVersion = "6";
      }
    ];
  };
}
