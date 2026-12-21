# swift-socket: Socket.
{ mkSwiftCMakePackage, fetchFromGitHub, swift-system }:

mkSwiftCMakePackage {
  pname = "swift-socket";
  version = "unstable-c8277623fe";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "Socket";
    rev = "c8277623fe513b320bb53b22c113bff114c78258";
    hash = "sha256-C82bqu7g0ghJcddkfmnxdN5zqVHKrgtNn8WRP6dD3ds=";
  };
  swiftDependencies = [ swift-system ];
}
