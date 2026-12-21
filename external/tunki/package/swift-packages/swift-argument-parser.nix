# swift-argument-parser from apple/swift-argument-parser at 1.8.2, as PureDarwin frameworks and libraries.
# Written by scripts/gen-swift-package-recipes.py from the package's manifest: regenerate it rather than editing it.
{ mkSwiftPackage, fetchFromGitHub }:

mkSwiftPackage {
  pname = "swift-argument-parser";
  version = "1.8.2";
  src = fetchFromGitHub {
    owner = "apple";
    repo = "swift-argument-parser";
    rev = "6a52f3251125d74daf04fcbd5e6f08a75d074382";
    hash = "sha256-BWm2ZbNIvlamNp8cxoicFlAcujjhH22VPzs67lEIXWU=";
  };
  swiftDependencies = [  ];
  cLibraries = [  ];
  spec = {
    package = "swift-argument-parser";
    modules = [
      {
        name = "ArgumentParser";
        kind = "swift";
        platforms = [ "target" ];
        exclude = [ "CMakeLists.txt" ];
        deps = [ "ArgumentParserToolInfo" ];
        swiftVersion = "6";
      }
      {
        name = "ArgumentParserToolInfo";
        kind = "swift";
        platforms = [ "target" ];
        exclude = [ "CMakeLists.txt" ];
        swiftVersion = "6";
      }
    ];
  };
}
