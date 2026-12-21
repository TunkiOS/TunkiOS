# swift-coremodel-sqlite: CoreModelSQLite.
{ mkSwiftCMakePackage, fetchFromGitHub, swift-coremodel, swift-sqlite }:

mkSwiftCMakePackage {
  pname = "swift-coremodel-sqlite";
  version = "unstable-9d8f9f1e30";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "CoreModel-SQLite";
    rev = "9d8f9f1e3063c8fff69ca96170608e5e333618ea";
    hash = "sha256-Cb/iXr5BKUSRmkeOoW7sP+b6pcXY9qlH62j7sOs3ajI=";
  };
  swiftDependencies = [ swift-coremodel swift-sqlite ];
}
