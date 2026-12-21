# swift-math: SwiftMath.
{ mkSwiftCMakePackage, fetchFromGitHub }:

mkSwiftCMakePackage {
  pname = "swift-math";
  version = "unstable-b6c70e0d55";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "swift-math";
    rev = "b6c70e0d55852876fb12223d3a76773fd3f56576";
    hash = "sha256-sQJjbx5HMLY2eOqVwfYwcxPl5uEHWBSTosIVqg2bA3Q=";
  };
}
