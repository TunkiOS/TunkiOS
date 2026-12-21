# swift-asn1: SwiftASN1.
{ mkSwiftCMakePackage, fetchFromGitHub }:

mkSwiftCMakePackage {
  pname = "swift-asn1";
  version = "1.8.1";
  src = fetchFromGitHub {
    owner = "apple";
    repo = "swift-asn1";
    rev = "1.8.1";
    hash = "sha256-589+h9CDOWTqLkyyHV9rwWS0wrXxPc41VC01MTu+lOw=";
  };
  installFromBuildDir = true;
  cmakePackage = "SwiftASN1";
  cmakeTargets = [ "SwiftASN1=SwiftASN1" ];
}
