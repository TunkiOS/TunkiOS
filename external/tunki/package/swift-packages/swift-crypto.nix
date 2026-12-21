# swift-crypto from apple/swift-crypto at 3.15.1, as PureDarwin frameworks and libraries.
# Written by scripts/gen-swift-package-recipes.py from the package's manifest: regenerate it rather than editing it.
{ mkSwiftPackage, fetchFromGitHub, swift-asn1 }:

mkSwiftPackage {
  pname = "swift-crypto";
  version = "3.15.1";
  src = fetchFromGitHub {
    owner = "apple";
    repo = "swift-crypto";
    rev = "95ba0316a9b733e92bb6b071255ff46263bbe7dc";
    hash = "sha256-RzoUBx4l12v0ZamSIAEpHHCRQXxJkXJCwVBEj7Qwg9I=";
  };
  swiftDependencies = [ swift-asn1 ];
  cLibraries = [  ];
  spec = {
    package = "swift-crypto";
    modules = [
      {
        name = "CCryptoBoringSSL";
        kind = "c";
        platforms = [ "target" ];
        exclude = [
          "hash.txt"
          "CMakeLists.txt"
          "crypto/bio/connect.cc"
          "crypto/bio/socket_helper.cc"
          "crypto/bio/socket.cc"
        ];
        resources = [
          {
            path = "PrivacyInfo.xcprivacy";
            rule = "copy";
          }
        ];
        hasLibrary = true;
        cDefines = [ ];
      }
      {
        name = "CCryptoBoringSSLShims";
        kind = "c";
        platforms = [ "target" ];
        exclude = [ "CMakeLists.txt" ];
        resources = [
          {
            path = "PrivacyInfo.xcprivacy";
            rule = "copy";
          }
        ];
        deps = [ "CCryptoBoringSSL" ];
        hasLibrary = true;
        cDefines = [ ];
      }
      {
        name = "Crypto";
        kind = "swift";
        platforms = [ "target" ];
        exclude = [
          "CMakeLists.txt"
          "AEADs/Nonces.swift.gyb"
          "Digests/Digests.swift.gyb"
          "Key Agreement/ECDH.swift.gyb"
          "Signatures/ECDSA.swift.gyb"
        ];
        resources = [
          {
            path = "PrivacyInfo.xcprivacy";
            rule = "copy";
          }
        ];
        swiftVersion = "5";
        swiftDefines = [ "CRYPTO_IN_SWIFTPM" ];
        upcomingFeatures = [ "MemberImportVisibility" ];
      }
      {
        name = "_CryptoExtras";
        kind = "swift";
        platforms = [ "target" ];
        exclude = [ "CMakeLists.txt" ];
        resources = [
          {
            path = "PrivacyInfo.xcprivacy";
            rule = "copy";
          }
        ];
        deps = [
          "CCryptoBoringSSL"
          "CCryptoBoringSSLShims"
          "CryptoBoringWrapper"
          "Crypto"
          "SwiftASN1"
        ];
        swiftVersion = "5";
        swiftDefines = [ "CRYPTO_IN_SWIFTPM" ];
        upcomingFeatures = [ "MemberImportVisibility" ];
      }
      {
        name = "CryptoBoringWrapper";
        kind = "swift";
        platforms = [ "target" ];
        exclude = [ "CMakeLists.txt" ];
        resources = [
          {
            path = "PrivacyInfo.xcprivacy";
            rule = "copy";
          }
        ];
        deps = [ "CCryptoBoringSSL" "CCryptoBoringSSLShims" ];
        swiftVersion = "5";
        upcomingFeatures = [ "MemberImportVisibility" ];
      }
    ];
  };
}
