# swift-harfbuzz from PureSwift/swift-harfbuzz at unstable-0c13e321d4, as PureDarwin frameworks and libraries.
# Written by scripts/gen-swift-package-recipes.py from the package's manifest: regenerate it rather than editing it.
{ mkSwiftPackage, fetchFromGitHub, c }:

mkSwiftPackage {
  pname = "swift-harfbuzz";
  version = "unstable-0c13e321d4";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "swift-harfbuzz";
    rev = "0c13e321d437bc43dbc3d66269ba08409565a455";
    hash = "sha256-zKrLSzxCgiBHESPYOff+KoKwJVGkzh640kDoaSpfOvk=";
  };
  swiftDependencies = [  ];
  cLibraries = [ c.harfbuzzNox ];
  spec = {
    package = "swift-harfbuzz";
    modules = [
      {
        name = "CHarfBuzz";
        kind = "system";
        platforms = [ "target" ];
        pkgConfig = "harfbuzz";
      }
      {
        name = "HarfBuzzSwift";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "CHarfBuzz" ];
        swiftVersion = "6";
      }
    ];
  };
}
