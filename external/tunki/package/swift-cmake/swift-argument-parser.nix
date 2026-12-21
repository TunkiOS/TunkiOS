# swift-argument-parser: ArgumentParser.
{ mkSwiftCMakePackage, fetchFromGitHub }:

mkSwiftCMakePackage {
  pname = "swift-argument-parser";
  version = "1.8.2";
  src = fetchFromGitHub {
    owner = "apple";
    repo = "swift-argument-parser";
    rev = "1.8.2";
    hash = "sha256-BWm2ZbNIvlamNp8cxoicFlAcujjhH22VPzs67lEIXWU=";
  };
  cmakeFlags = [ "-DBUILD_EXAMPLES=OFF" ];
  installFromBuildDir = true;
  cmakePackage = "ArgumentParser";
  cmakeTargets = [ "ArgumentParser=ArgumentParser" ];
}
