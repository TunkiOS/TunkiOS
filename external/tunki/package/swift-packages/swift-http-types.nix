# swift-http-types from apple/swift-http-types at 1.9.0, as PureDarwin frameworks and libraries.
# Written by scripts/gen-swift-package-recipes.py from the package's manifest: regenerate it rather than editing it.
{ mkSwiftPackage, fetchFromGitHub }:

mkSwiftPackage {
  pname = "swift-http-types";
  version = "1.9.0";
  src = fetchFromGitHub {
    owner = "apple";
    repo = "swift-http-types";
    rev = "622ede3abceeb0e842ff67f711a945042e6b911f";
    hash = "sha256-cchJe8Ys8Xxy2DHgu48BgNYoiR9wgN1Ao40vKFIuQc8=";
  };
  swiftDependencies = [  ];
  cLibraries = [  ];
  spec = {
    package = "swift-http-types";
    modules = [
      {
        name = "HTTPTypes";
        kind = "swift";
        platforms = [ "target" ];
        swiftVersion = "6";
        swiftDefines = [ "FoundationURL" ];
        experimentalFeatures = [
          "AvailabilityMacro=HTTPTypes 1.0: macOS 10.0"
          "AvailabilityMacro=HTTPTypes 1.1: macOS 10.0"
          "AvailabilityMacro=HTTPTypes 1.2: macOS 10.0"
          "AvailabilityMacro=HTTPTypes 1.3: macOS 10.0"
          "AvailabilityMacro=HTTPTypes 1.6: macOS 10.0"
          "AvailabilityMacro=HTTPTypes 1.7: macOS 10.0"
          "AvailabilityMacro=HTTPTypes 1.9: macOS 10.0"
        ];
        upcomingFeatures = [ "InternalImportsByDefault" "MemberImportVisibility" ];
      }
      {
        name = "HTTPTypesFoundation";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "HTTPTypes" ];
        swiftVersion = "6";
        swiftDefines = [ "FoundationURL" ];
        experimentalFeatures = [
          "AvailabilityMacro=HTTPTypes 1.0: macOS 10.0"
          "AvailabilityMacro=HTTPTypes 1.1: macOS 10.0"
          "AvailabilityMacro=HTTPTypes 1.2: macOS 10.0"
          "AvailabilityMacro=HTTPTypes 1.3: macOS 10.0"
          "AvailabilityMacro=HTTPTypes 1.6: macOS 10.0"
          "AvailabilityMacro=HTTPTypes 1.7: macOS 10.0"
          "AvailabilityMacro=HTTPTypes 1.9: macOS 10.0"
        ];
        upcomingFeatures = [ "InternalImportsByDefault" "MemberImportVisibility" ];
      }
    ];
  };
}
