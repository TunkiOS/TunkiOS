# swift-jpeg from PureSwift/swift-jpeg at unstable-902863baa3, as PureDarwin frameworks and libraries.
# Written by scripts/gen-swift-package-recipes.py from the package's manifest: regenerate it rather than editing it.
{ mkSwiftPackage, fetchFromGitHub }:

mkSwiftPackage {
  pname = "swift-jpeg";
  version = "unstable-902863baa3";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "swift-jpeg";
    rev = "902863baa351bc20907c70d6fc076d6954d51edc";
    hash = "sha256-Bl3gW/auN14BS9CVwua4uRVmG6ZPkSDeWRM5D+qvtRQ=";
  };
  swiftDependencies = [  ];
  cLibraries = [  ];
  spec = {
    package = "swift-jpeg";
    modules = [
      {
        name = "JPEG";
        kind = "swift";
        platforms = [ "target" ];
        swiftVersion = "6";
        upcomingFeatures = [ "ExistentialAny" ];
      }
      {
        name = "CTurboJPEG";
        kind = "c";
        platforms = [ "target" ];
        exclude = [ "LICENSE" ];
        hasLibrary = true;
        cDefines = [ ];
      }
      {
        name = "CCPUFeatures";
        kind = "c";
        platforms = [ "target" ];
        hasLibrary = true;
        cDefines = [ ];
      }
      {
        name = "CJPEGAccel";
        kind = "c";
        platforms = [ "target" ];
        deps = [ "CCPUFeatures" ];
        hasLibrary = true;
        cDefines = [ ];
      }
      {
        name = "JPEGAccelerate";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "JPEG" "CJPEGAccel" "CCPUFeatures" ];
        swiftVersion = "6";
        upcomingFeatures = [ "ExistentialAny" ];
      }
      {
        name = "TurboJPEGABI";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "JPEG" "CTurboJPEG" "JPEGAccelerate" ];
        swiftVersion = "6";
        upcomingFeatures = [ "ExistentialAny" ];
      }
    ];
  };
}
