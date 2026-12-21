# coremodel from PureSwift/CoreModel at 2.11.2, as PureDarwin frameworks and libraries.
# Written by scripts/gen-swift-package-recipes.py from the package's manifest: regenerate it rather than editing it.
{ mkSwiftPackage, fetchFromGitHub, swift-syntax }:

mkSwiftPackage {
  pname = "coremodel";
  version = "2.11.2";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "CoreModel";
    rev = "944c938874689c5ae43a5e4c2e685993a72dc099";
    hash = "sha256-x27LYza+/PM2M+KvHoKTgGkwcvEh2iRz2s8/9MKkYOg=";
  };
  swiftDependencies = [ swift-syntax ];
  cLibraries = [  ];
  spec = {
    package = "coremodel";
    modules = [
      {
        name = "CoreModel";
        kind = "swift";
        platforms = [ "target" ];
        macros = [ "CoreModelMacros" ];
        swiftVersion = "6";
        swiftDefines = [ "SWIFTPM_ENABLE_MACROS" ];
      }
      {
        name = "CoreDataModel";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "CoreModel" ];
        swiftVersion = "5";
      }
    ];
    tools = [
      {
        name = "CoreModelMacros";
        kind = "macro";
        deps = [ "SwiftSyntaxMacros" "SwiftCompilerPlugin" ];
        swiftVersion = "6";
      }
    ];
  };
}
