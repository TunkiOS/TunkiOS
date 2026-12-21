# swift-crypto: Crypto and CryptoExtras.
{ mkSwiftCMakePackage, fetchFromGitHub, swift-asn1 }:

mkSwiftCMakePackage {
  pname = "swift-crypto";
  version = "5.4.0";
  src = fetchFromGitHub {
    owner = "apple";
    repo = "swift-crypto";
    rev = "5.4.0";
    hash = "sha256-lQl8eHt5hJyGo+jrwVBGFInLAcSTuPLsmNX9LcL4t8o=";
  };
  swiftDependencies = [ swift-asn1 ];
  installFromBuildDir = true;
  cModuleDirs = [
    "CCryptoBoringSSL:Sources/CCryptoBoringSSL/include"
    "CXKCP:Sources/CXKCP/include"
    "CXKCPShims:Sources/CXKCPShims/include"
  ];
  cmakePackage = "SwiftCrypto";
  cmakeTargets = [
    "Crypto=Crypto"
    "CryptoExtras=CryptoExtras"
    "_CryptoExtras=CryptoExtras"
  ];
}
