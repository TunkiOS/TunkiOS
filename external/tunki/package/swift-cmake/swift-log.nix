# swift-log: Logging.
{ mkSwiftCMakePackage, fetchFromGitHub }:

mkSwiftCMakePackage {
  pname = "swift-log";
  version = "1.18.0";
  src = fetchFromGitHub {
    owner = "apple";
    repo = "swift-log";
    rev = "1.18.0";
    hash = "sha256-lw+ivOoDLyxKS1oaU2zFKqEDd9Ao3oQZSrsgcY+0yJQ=";
  };
  installFromBuildDir = true;
}
