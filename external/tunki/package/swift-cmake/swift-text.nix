# swift-text: SwiftTextFont and SwiftText, which shapes with HarfBuzz.
{ mkSwiftCMakePackage, fetchFromGitHub, swift-binary-parsing, swift-harfbuzz, swift-freetype, swift-fontconfig }:

mkSwiftCMakePackage {
  pname = "swift-text";
  version = "unstable-df4bb83324";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "swift-text";
    rev = "df4bb83324f2683ddb67fd3dafad8c33ce44f2e7";
    hash = "sha256-21PLRKg1QKCoFabFKFGtxZDujV/LjL89pBNFa/N9UJs=";
  };
  swiftDependencies = [ swift-binary-parsing swift-harfbuzz swift-freetype swift-fontconfig ];
}
