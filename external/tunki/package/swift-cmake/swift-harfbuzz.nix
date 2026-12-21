# swift-harfbuzz: HarfBuzzSwift, over HarfBuzz.
{ mkSwiftCMakePackage, fetchFromGitHub }:

mkSwiftCMakePackage {
  pname = "swift-harfbuzz";
  version = "unstable-0c13e321d4";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "swift-harfbuzz";
    rev = "0c13e321d437bc43dbc3d66269ba08409565a455";
    hash = "sha256-zKrLSzxCgiBHESPYOff+KoKwJVGkzh640kDoaSpfOvk=";
  };
}
