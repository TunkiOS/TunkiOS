# webkit from PureSwift/WebKit at unstable-5464f5c80f, as PureDarwin frameworks and libraries.
# Written by scripts/gen-swift-package-recipes.py from the package's manifest: regenerate it rather than editing it.
{ mkSwiftPackage, fetchFromGitHub, cacao }:

mkSwiftPackage {
  pname = "webkit";
  version = "unstable-5464f5c80f";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "WebKit";
    rev = "5464f5c80f9ac079bfccb467101b7704bc780b9d";
    hash = "sha256-cmOyeUd/cjHgG4YR82+mZcVZ/XTDYpZClKqTh5cTrig=";
  };
  swiftDependencies = [ cacao ];
  cLibraries = [  ];
  spec = {
    package = "webkit";
    modules = [
      {
        name = "WPEWebKit";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "CacaoRender" ];
        swiftVersion = "6";
      }
    ];
  };
}
