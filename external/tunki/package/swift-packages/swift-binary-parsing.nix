# swift-binary-parsing from PureSwift/swift-binary-parsing at unstable-1a413023b4, as PureDarwin frameworks and libraries.
# Written by scripts/gen-swift-package-recipes.py from the package's manifest: regenerate it rather than editing it.
{ mkSwiftPackage, fetchFromGitHub, swift-syntax }:

mkSwiftPackage {
  pname = "swift-binary-parsing";
  version = "unstable-1a413023b4";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "swift-binary-parsing";
    rev = "1a413023b4e37298715c7e897dfd10274cf444ed";
    hash = "sha256-vDPwpbyKhzG1dCB+xjl/tfa5byTehAy77wwiPvXgZSs=";
  };
  swiftDependencies = [ swift-syntax ];
  cLibraries = [  ];
  spec = {
    package = "swift-binary-parsing";
    modules = [
      {
        name = "BinaryParsing";
        kind = "swift";
        platforms = [ "target" ];
        macros = [ "BinaryParsingMacros" ];
        swiftVersion = "6";
        experimentalFeatures = [ "Extern" "Lifetimes" ];
        strictMemorySafety = true;
      }
    ];
    tools = [
      {
        name = "BinaryParsingMacros";
        kind = "macro";
        deps = [ "SwiftSyntax" "SwiftSyntaxMacros" "SwiftSyntaxBuilder" "SwiftCompilerPlugin" ];
        swiftVersion = "6";
        upcomingFeatures = [ "MemberImportVisibility" ];
      }
    ];
  };
}
