# swift-collections: Collections and its modules.
{ mkSwiftCMakePackage, fetchFromGitHub }:

mkSwiftCMakePackage {
  pname = "swift-collections";
  version = "1.7.8";
  src = fetchFromGitHub {
    owner = "apple";
    repo = "swift-collections";
    rev = "1.7.8";
    hash = "sha256-Hp+lMkL3mpLLBtvNNmRcR+cgQnqxe5ajyJOHFIhh5qo=";
  };
  installFromBuildDir = true;
}
