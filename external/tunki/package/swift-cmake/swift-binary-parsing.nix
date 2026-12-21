# swift-binary-parsing: BinaryParsing.
{ mkSwiftCMakePackage, fetchFromGitHub }:

mkSwiftCMakePackage {
  pname = "swift-binary-parsing";
  version = "unstable-1a413023b4";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "swift-binary-parsing";
    rev = "1a413023b4e37298715c7e897dfd10274cf444ed";
    hash = "sha256-vDPwpbyKhzG1dCB+xjl/tfa5byTehAy77wwiPvXgZSs=";
  };
}
