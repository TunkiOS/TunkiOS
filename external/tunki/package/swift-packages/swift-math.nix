# swift-math from PureSwift/swift-math at unstable-b6c70e0d55, as PureDarwin frameworks and libraries.
# Written by scripts/gen-swift-package-recipes.py from the package's manifest: regenerate it rather than editing it.
{ mkSwiftPackage, fetchFromGitHub }:

mkSwiftPackage {
  pname = "swift-math";
  version = "unstable-b6c70e0d55";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "swift-math";
    rev = "b6c70e0d55852876fb12223d3a76773fd3f56576";
    hash = "sha256-sQJjbx5HMLY2eOqVwfYwcxPl5uEHWBSTosIVqg2bA3Q=";
  };
  swiftDependencies = [  ];
  cLibraries = [  ];
  spec = {
    package = "swift-math";
    modules = [
      {
        name = "SwiftMath";
        kind = "swift";
        platforms = [ "target" ];
        swiftVersion = "6";
      }
    ];
  };
}
