# swift-certificates from apple/swift-certificates at 1.21.2, as PureDarwin frameworks and libraries.
# Written by scripts/gen-swift-package-recipes.py from the package's manifest: regenerate it rather than editing it.
{ mkSwiftPackage, fetchFromGitHub, swift-asn1, swift-crypto }:

mkSwiftPackage {
  pname = "swift-certificates";
  version = "1.21.2";
  src = fetchFromGitHub {
    owner = "apple";
    repo = "swift-certificates";
    rev = "ac5e08be49ab662815859ef1029b757fa857ae2c";
    hash = "sha256-hMJhooe5sEd6i3Uw3DsM9c5oDTkj+JitzKdOYjR590Y=";
  };
  swiftDependencies = [ swift-asn1 swift-crypto ];
  cLibraries = [  ];
  spec = {
    package = "swift-certificates";
    modules = [
      {
        name = "X509";
        kind = "swift";
        platforms = [ "target" ];
        exclude = [ "CMakeLists.txt" ];
        deps = [ "_CertificateInternals" "SwiftASN1" "Crypto" "_CryptoExtras" ];
        swiftVersion = "6";
        upcomingFeatures = [ "MemberImportVisibility" ];
      }
      {
        name = "_CertificateInternals";
        kind = "swift";
        platforms = [ "target" ];
        exclude = [ "CMakeLists.txt" ];
        swiftVersion = "6";
        upcomingFeatures = [ "MemberImportVisibility" ];
      }
    ];
  };
}
