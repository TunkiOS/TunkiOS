# swift-sqlite: SQLite, over SQLite.
{ mkSwiftCMakePackage, fetchFromGitHub }:

mkSwiftCMakePackage {
  pname = "swift-sqlite";
  version = "unstable-2b92ab9b1f";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "SQLite";
    rev = "2b92ab9b1f10dccb8e72377b4833faddb77c9f82";
    hash = "sha256-oxsWGYSmSgXODHyLMf+T6ZrL9mCBQLlBIieEPHcFuWI=";
  };
}
