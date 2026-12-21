# coremodel-sqlite from PureSwift/CoreModel-SQLite at 0.3.4, as PureDarwin frameworks and libraries.
# Written by scripts/gen-swift-package-recipes.py from the package's manifest: regenerate it rather than editing it.
{ mkSwiftPackage, fetchFromGitHub, coremodel, sqlite }:

mkSwiftPackage {
  pname = "coremodel-sqlite";
  version = "0.3.4";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "CoreModel-SQLite";
    rev = "e7d171ebd323e61e15c0a44fe4e9efb72e2698cd";
    hash = "sha256-bf/T4JTax3I7BnvEPmF32tWchQHVDsWo1H4PE3rdSjw=";
  };
  swiftDependencies = [ coremodel sqlite ];
  cLibraries = [  ];
  spec = {
    package = "coremodel-sqlite";
    modules = [
      {
        name = "CoreModelSQLite";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "CoreModel" "SQLite" ];
        swiftVersion = "6";
      }
    ];
  };
}
