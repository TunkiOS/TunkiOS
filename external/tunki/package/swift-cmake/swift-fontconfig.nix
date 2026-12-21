# swift-fontconfig: FontConfig, over Fontconfig.
{ mkSwiftCMakePackage, fetchFromGitHub, swift-freetype }:

mkSwiftCMakePackage {
  pname = "swift-fontconfig";
  version = "unstable-cd1f5d2f57";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "FontConfig";
    rev = "cd1f5d2f57e946447d4f84d33e67d64111ce3e5d";
    hash = "sha256-0qR2m+Pea3rho9loUSkf0efivBV2fZS5oUTxbliVZis=";
  };
  swiftDependencies = [ swift-freetype ];
}
