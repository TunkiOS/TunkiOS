# swift-system from apple/swift-system at 1.9.1, as PureDarwin frameworks and libraries.
# Written by scripts/gen-swift-package-recipes.py from the package's manifest: regenerate it rather than editing it.
{ mkSwiftPackage, fetchFromGitHub }:

mkSwiftPackage {
  pname = "swift-system";
  version = "1.9.1";
  src = fetchFromGitHub {
    owner = "apple";
    repo = "swift-system";
    rev = "97add3185a407c9c2a8b5a09578c49bda2706dba";
    hash = "sha256-c0AHCN7Nj9C/j8ZBEMk4PMedBTkcqaZj1KZv6uRBAKQ=";
  };
  swiftDependencies = [  ];
  cLibraries = [  ];
  spec = {
    package = "swift-system";
    modules = [
      {
        name = "CSystem";
        kind = "c";
        platforms = [ "target" ];
        exclude = [ "CMakeLists.txt" ];
        hasLibrary = true;
        cDefines = [ ];
      }
      {
        name = "SystemPackage";
        kind = "swift";
        platforms = [ "target" ];
        path = "Sources/System";
        exclude = [ "CMakeLists.txt" "IORing" ];
        deps = [ "CSystem" ];
        swiftVersion = "6";
        swiftDefines = [ "SYSTEM_PACKAGE_DARWIN" "SYSTEM_PACKAGE" ];
        experimentalFeatures = [
          "AvailabilityMacro=System 0.0.1:macOS 10.10, iOS 8.0, watchOS 2.0, tvOS 9.0, visionOS 1.0"
          "AvailabilityMacro=System 0.0.2:macOS 10.10, iOS 8.0, watchOS 2.0, tvOS 9.0, visionOS 1.0"
          "AvailabilityMacro=System 0.0.3:macOS 10.10, iOS 8.0, watchOS 2.0, tvOS 9.0, visionOS 1.0"
          "AvailabilityMacro=System 1.1.0:macOS 10.10, iOS 8.0, watchOS 2.0, tvOS 9.0, visionOS 1.0"
          "AvailabilityMacro=System 1.1.1:macOS 10.10, iOS 8.0, watchOS 2.0, tvOS 9.0, visionOS 1.0"
          "AvailabilityMacro=System 1.2.0:macOS 10.10, iOS 8.0, watchOS 2.0, tvOS 9.0, visionOS 1.0"
          "AvailabilityMacro=System 1.2.1:macOS 10.10, iOS 8.0, watchOS 2.0, tvOS 9.0, visionOS 1.0"
          "AvailabilityMacro=System 1.3.0:macOS 10.10, iOS 8.0, watchOS 2.0, tvOS 9.0, visionOS 1.0"
          "AvailabilityMacro=System 1.3.1:macOS 10.10, iOS 8.0, watchOS 2.0, tvOS 9.0, visionOS 1.0"
          "AvailabilityMacro=System 1.3.2:macOS 10.10, iOS 8.0, watchOS 2.0, tvOS 9.0, visionOS 1.0"
          "AvailabilityMacro=System 1.4.0:macOS 10.10, iOS 8.0, watchOS 2.0, tvOS 9.0, visionOS 1.0"
          "AvailabilityMacro=System 1.7.0:macOS 10.10, iOS 8.0, watchOS 2.0, tvOS 9.0, visionOS 1.0"
          "AvailabilityMacro=System 1.9.0:macOS 10.10, iOS 8.0, watchOS 2.0, tvOS 9.0, visionOS 1.0"
          "AvailabilityMacro=System 199:macOS 10.10, iOS 8.0, watchOS 2.0, tvOS 9.0, visionOS 1.0"
          "Lifetimes"
        ];
        upcomingFeatures = [ "MemberImportVisibility" ];
      }
    ];
  };
}
