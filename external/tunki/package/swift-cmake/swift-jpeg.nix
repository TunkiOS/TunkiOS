# swift-jpeg: JPEG.
{ mkSwiftCMakePackage, fetchFromGitHub }:

mkSwiftCMakePackage {
  pname = "swift-jpeg";
  version = "unstable-bf9dbfa501";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "swift-jpeg";
    rev = "bf9dbfa501149d436f2087f210efab6d2252828b";
    hash = "sha256-Lyqyyj3NXFq3SKJ9+Yi5KgybkU2gRFIqlQmH4nEkogA=";
  };
}
