# swift-certificates: X509.
{ mkSwiftCMakePackage, fetchFromGitHub, swift-asn1, swift-crypto }:

mkSwiftCMakePackage {
  pname = "swift-certificates";
  version = "1.23.1";
  src = fetchFromGitHub {
    owner = "apple";
    repo = "swift-certificates";
    rev = "1.23.1";
    hash = "sha256-Rh66D9fy6O8uIx/cwNW406G6y+7++tYGiOi14uAmoR0=";
  };
  swiftDependencies = [ swift-asn1 swift-crypto ];
  installFromBuildDir = true;
}
