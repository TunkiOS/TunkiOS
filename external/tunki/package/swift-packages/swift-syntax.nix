# swift-syntax from swiftlang/swift-syntax at 604.0.0, as PureDarwin frameworks and libraries.
# Written by scripts/gen-swift-package-recipes.py from the package's manifest: regenerate it rather than editing it.
{ mkSwiftPackage, fetchFromGitHub }:

mkSwiftPackage {
  pname = "swift-syntax";
  version = "604.0.0";
  src = fetchFromGitHub {
    owner = "swiftlang";
    repo = "swift-syntax";
    rev = "050f1a346fbbac0ca2cfb15a95274f7bd1cf0ccf";
    hash = "sha256-qRs7x0c8RSIC7yXjUDnF6HaEhkWsXPeAoLa9Tc538cI=";
  };
  swiftDependencies = [  ];
  cLibraries = [  ];
  spec = {
    package = "swift-syntax";
    modules = [
      {
        name = "_SwiftSyntaxCShims";
        kind = "c";
        platforms = [ "host" ];
        hasLibrary = true;
        cDefines = [ ];
      }
      {
        name = "SwiftBasicFormat";
        kind = "swift";
        platforms = [ "host" ];
        exclude = [ "CMakeLists.txt" ];
        deps = [ "SwiftSyntax" ];
        swiftVersion = "5";
      }
      {
        name = "SwiftCompilerPlugin";
        kind = "swift";
        platforms = [ "host" ];
        exclude = [ "CMakeLists.txt" ];
        deps = [ "SwiftCompilerPluginMessageHandling" "SwiftSyntaxMacros" ];
        swiftVersion = "5";
      }
      {
        name = "SwiftCompilerPluginMessageHandling";
        kind = "swift";
        platforms = [ "host" ];
        exclude = [ "CMakeLists.txt" ];
        deps = [
          "_SwiftSyntaxCShims"
          "SwiftDiagnostics"
          "SwiftOperators"
          "SwiftParser"
          "SwiftSyntax"
          "SwiftSyntaxMacros"
          "SwiftSyntaxMacroExpansion"
        ];
        swiftVersion = "5";
      }
      {
        name = "SwiftDiagnostics";
        kind = "swift";
        platforms = [ "host" ];
        exclude = [ "CMakeLists.txt" ];
        deps = [ "SwiftSyntax" ];
        swiftVersion = "5";
      }
      {
        name = "SwiftIfConfig";
        kind = "swift";
        platforms = [ "host" ];
        exclude = [ "CMakeLists.txt" ];
        deps = [
          "SwiftSyntax"
          "SwiftSyntaxBuilder"
          "SwiftDiagnostics"
          "SwiftOperators"
          "SwiftParser"
        ];
        swiftVersion = "5";
      }
      {
        name = "SwiftSyntax";
        kind = "swift";
        platforms = [ "host" ];
        exclude = [ "CMakeLists.txt" ];
        deps = [
          "_SwiftSyntaxCShims"
          "SwiftSyntax509"
          "SwiftSyntax510"
          "SwiftSyntax600"
          "SwiftSyntax601"
          "SwiftSyntax602"
          "SwiftSyntax603"
          "SwiftSyntax604"
        ];
        swiftVersion = "5";
      }
      {
        name = "SwiftSyntax509";
        kind = "swift";
        platforms = [ "host" ];
        path = "Sources/VersionMarkerModules/SwiftSyntax509";
        swiftVersion = "5";
      }
      {
        name = "SwiftSyntax510";
        kind = "swift";
        platforms = [ "host" ];
        path = "Sources/VersionMarkerModules/SwiftSyntax510";
        swiftVersion = "5";
      }
      {
        name = "SwiftSyntax600";
        kind = "swift";
        platforms = [ "host" ];
        path = "Sources/VersionMarkerModules/SwiftSyntax600";
        swiftVersion = "5";
      }
      {
        name = "SwiftSyntax601";
        kind = "swift";
        platforms = [ "host" ];
        path = "Sources/VersionMarkerModules/SwiftSyntax601";
        swiftVersion = "5";
      }
      {
        name = "SwiftSyntax602";
        kind = "swift";
        platforms = [ "host" ];
        path = "Sources/VersionMarkerModules/SwiftSyntax602";
        swiftVersion = "5";
      }
      {
        name = "SwiftSyntax603";
        kind = "swift";
        platforms = [ "host" ];
        path = "Sources/VersionMarkerModules/SwiftSyntax603";
        swiftVersion = "5";
      }
      {
        name = "SwiftSyntax604";
        kind = "swift";
        platforms = [ "host" ];
        path = "Sources/VersionMarkerModules/SwiftSyntax604";
        swiftVersion = "5";
      }
      {
        name = "SwiftSyntaxBuilder";
        kind = "swift";
        platforms = [ "host" ];
        exclude = [ "CMakeLists.txt" ];
        deps = [
          "SwiftBasicFormat"
          "SwiftParser"
          "SwiftDiagnostics"
          "SwiftParserDiagnostics"
          "SwiftSyntax"
        ];
        swiftVersion = "5";
      }
      {
        name = "SwiftSyntaxMacros";
        kind = "swift";
        platforms = [ "host" ];
        exclude = [ "CMakeLists.txt" ];
        deps = [
          "SwiftDiagnostics"
          "SwiftIfConfig"
          "SwiftParser"
          "SwiftSyntax"
          "SwiftSyntaxBuilder"
        ];
        swiftVersion = "5";
      }
      {
        name = "SwiftSyntaxMacroExpansion";
        kind = "swift";
        platforms = [ "host" ];
        exclude = [ "CMakeLists.txt" ];
        deps = [
          "SwiftSyntax"
          "SwiftSyntaxBuilder"
          "SwiftSyntaxMacros"
          "SwiftDiagnostics"
          "SwiftOperators"
        ];
        swiftVersion = "5";
      }
      {
        name = "SwiftParser";
        kind = "swift";
        platforms = [ "host" ];
        exclude = [ "CMakeLists.txt" "README.md" ];
        deps = [ "SwiftSyntax" ];
        swiftVersion = "5";
      }
      {
        name = "SwiftParserDiagnostics";
        kind = "swift";
        platforms = [ "host" ];
        exclude = [ "CMakeLists.txt" ];
        deps = [ "SwiftBasicFormat" "SwiftDiagnostics" "SwiftParser" "SwiftSyntax" ];
        swiftVersion = "5";
      }
      {
        name = "SwiftOperators";
        kind = "swift";
        platforms = [ "host" ];
        exclude = [ "CMakeLists.txt" ];
        deps = [ "SwiftDiagnostics" "SwiftParser" "SwiftSyntax" ];
        swiftVersion = "5";
      }
    ];
  };
}
