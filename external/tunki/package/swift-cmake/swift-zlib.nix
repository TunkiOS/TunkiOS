# swift-zlib: LZ77, Zlib and GZip.
{ mkSwiftCMakePackage, fetchFromGitHub }:

mkSwiftCMakePackage {
  pname = "swift-zlib";
  version = "unstable-713785f0bb";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "swift-zlib";
    rev = "713785f0bb419a2054c060b3009c1de66781ffe0";
    hash = "sha256-X887b5AH9al7jZbumWgHQy7ifn9kObv6yvtA90I2L9U=";
  };
}
