# swift-png: PNG.
{ mkSwiftCMakePackage, fetchFromGitHub, swift-zlib }:

mkSwiftCMakePackage {
  pname = "swift-png";
  version = "unstable-59e66bbb75";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "swift-png";
    rev = "59e66bbb751c0c9d192ea5cc267d7257926e4c11";
    hash = "sha256-P6xCLks7EgimAuHWncMZRtmU9A5vTOk8BOc4apq6j6c=";
  };
  swiftDependencies = [ swift-zlib ];
}
