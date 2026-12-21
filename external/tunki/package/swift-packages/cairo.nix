# cairo from PureSwift/Cairo at 1.4.0, as PureDarwin frameworks and libraries.
# Written by scripts/gen-swift-package-recipes.py from the package's manifest: regenerate it rather than editing it.
{ mkSwiftPackage, fetchFromGitHub, fontconfig, swift-freetype, c }:

mkSwiftPackage {
  pname = "cairo";
  version = "1.4.0";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "Cairo";
    rev = "10f92a4d1cd9c47a5eba39743907f4ec9381ea01";
    hash = "sha256-U0WZhktXBMXTsLfWLygDadJsmMOEtUvsNCMPXydKoA8=";
  };
  swiftDependencies = [ fontconfig swift-freetype ];
  cLibraries = [ c.cairoNox ];
  spec = {
    package = "cairo";
    modules = [
      {
        name = "Cairo";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "CCairo" "FreeTypeSwift" "FontConfig" ];
        swiftVersion = "6";
      }
      {
        name = "CCairo";
        kind = "system";
        platforms = [ "target" ];
        pkgConfig = "cairo";
      }
    ];
  };
}
