# swift-asn1 from apple/swift-asn1 at 1.8.1, as PureDarwin frameworks and libraries.
# Written by scripts/gen-swift-package-recipes.py from the package's manifest: regenerate it rather than editing it.
{ mkSwiftPackage, fetchFromGitHub }:

mkSwiftPackage {
  pname = "swift-asn1";
  version = "1.8.1";
  src = fetchFromGitHub {
    owner = "apple";
    repo = "swift-asn1";
    rev = "298eca20ac3bff311aea140d21ee221f1cc04460";
    hash = "sha256-589+h9CDOWTqLkyyHV9rwWS0wrXxPc41VC01MTu+lOw=";
  };
  swiftDependencies = [  ];
  cLibraries = [  ];
  spec = {
    package = "swift-asn1";
    modules = [
      {
        name = "SwiftASN1";
        kind = "swift";
        platforms = [ "target" ];
        exclude = [ "CMakeLists.txt" ];
        swiftVersion = "6";
        upcomingFeatures = [ "ExistentialAny" "MemberImportVisibility" ];
        strictMemorySafety = true;
      }
    ];
  };
}
