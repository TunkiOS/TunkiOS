# swift-system: System, as the SystemPackage module.
{ mkSwiftCMakePackage, fetchFromGitHub }:

mkSwiftCMakePackage {
  pname = "swift-system";
  version = "1.9.1";
  src = fetchFromGitHub {
    owner = "apple";
    repo = "swift-system";
    rev = "1.9.1";
    hash = "sha256-c0AHCN7Nj9C/j8ZBEMk4PMedBTkcqaZj1KZv6uRBAKQ=";
  };
  installFromBuildDir = true;
  cModuleDirs = [
    "CSystem:Sources/CSystem/include"
    "CSystemStatFS:Sources/CSystemStatFS"
  ];
  cmakePackage = "SwiftSystem";
  cmakeTargets = [ "SwiftSystem::SystemPackage=SystemPackage" ];
}
