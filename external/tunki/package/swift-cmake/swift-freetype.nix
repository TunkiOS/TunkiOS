# swift-freetype: FreeTypeSwift, over FreeType.
{ mkSwiftCMakePackage, fetchFromGitHub }:

mkSwiftCMakePackage {
  pname = "swift-freetype";
  version = "unstable-b4a2355aad";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "swift-freetype";
    rev = "b4a2355aad92042f457057ce38d50108ea395939";
    hash = "sha256-EatNAn8EHVPE/t+qfs4aNHcdi/FwSdpUnhOkY4a81jQ=";
  };
}
