# swift-coremodel: CoreModel.
{ mkSwiftCMakePackage, fetchFromGitHub }:

mkSwiftCMakePackage {
  pname = "swift-coremodel";
  version = "unstable-e94bc3abfd";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "CoreModel";
    rev = "e94bc3abfd2b06df9c776fdc8166f68677993759";
    hash = "sha256-x++MCK5pX6sQFuRjUYTcj3pfZLTX1Siq10uAzNRykXM=";
  };
}
