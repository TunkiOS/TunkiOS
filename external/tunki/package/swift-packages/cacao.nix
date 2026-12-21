# cacao from PureSwift/Cacao at unstable-0126fe2637, as PureDarwin frameworks and libraries.
# Written by scripts/gen-swift-package-recipes.py from the package's manifest: regenerate it rather than editing it.
{ mkSwiftPackage, fetchFromGitHub, dbus, silica, swift-syntax }:

mkSwiftPackage {
  pname = "cacao";
  version = "unstable-0126fe2637";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "Cacao";
    rev = "0126fe26372a65889888711056b0f0558556ccb1";
    hash = "sha256-jEO0xqMAj+JHVZfuwrpWf0uvWjXCh0d63swvbbVb0Jc=";
  };
  swiftDependencies = [ dbus silica swift-syntax ];
  cLibraries = [  ];
  spec = {
    package = "cacao";
    modules = [
      {
        name = "CacaoRender";
        kind = "swift";
        platforms = [ "target" ];
        exclude = [ "CMakeLists.txt" ];
        swiftVersion = "6";
      }
      {
        name = "CacaoTokens";
        kind = "swift";
        platforms = [ "target" ];
        exclude = [ "CMakeLists.txt" ];
        deps = [ "CacaoRender" ];
        swiftVersion = "6";
      }
      {
        name = "Cacao";
        kind = "swift";
        platforms = [ "target" ];
        exclude = [ "CMakeLists.txt" ];
        deps = [ "CacaoRender" "CacaoTokens" ];
        macros = [ "CacaoMacros" ];
        swiftVersion = "6";
      }
      {
        name = "CacaoScrollPhysics";
        kind = "swift";
        platforms = [ "target" ];
        exclude = [ "CMakeLists.txt" ];
        swiftVersion = "6";
      }
      {
        name = "CacaoIconTheme";
        kind = "swift";
        platforms = [ "target" ];
        exclude = [ "CMakeLists.txt" ];
        swiftVersion = "6";
      }
      {
        name = "CacaoCompositor";
        kind = "swift";
        platforms = [ "target" ];
        exclude = [ "CMakeLists.txt" ];
        deps = [ "CacaoRender" "Silica" "SilicaQuartz" ];
        swiftVersion = "6";
      }
      {
        name = "CacaoDBus";
        kind = "swift";
        platforms = [ "target" ];
        exclude = [ "CMakeLists.txt" ];
        deps = [ "CacaoTokens" "DBus" "FreedesktopPortal" ];
        swiftVersion = "6";
      }
      {
        name = "CacaoDBusMenu";
        kind = "swift";
        platforms = [ "target" ];
        exclude = [ "CMakeLists.txt" ];
        deps = [ "DBus" "StatusNotifier" ];
        swiftVersion = "6";
      }
    ];
    tools = [
      {
        name = "CacaoMacros";
        kind = "macro";
        exclude = [ "CMakeLists.txt" ];
        deps = [ "SwiftSyntaxMacros" "SwiftCompilerPlugin" "SwiftDiagnostics" ];
        swiftVersion = "6";
      }
    ];
  };
}
