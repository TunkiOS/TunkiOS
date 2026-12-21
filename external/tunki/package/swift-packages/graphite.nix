# graphite from PureSwift/Graphite at unstable-a35a399f25, as PureDarwin frameworks and libraries.
# Written by scripts/gen-swift-package-recipes.py from the package's manifest: regenerate it rather than editing it.
{ mkSwiftPackage, fetchFromGitHub, cacao, swift-freetype }:

mkSwiftPackage {
  pname = "graphite";
  version = "unstable-a35a399f25";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "Graphite";
    rev = "a35a399f25b459839c99b37fd6524a74fdbb2cf5";
    hash = "sha256-BftKfrYuaM+MQ4WXBy8jWqXoG30WhlXJTYFwRlnmTrU=";
  };
  swiftDependencies = [ cacao swift-freetype ];
  cLibraries = [  ];
  spec = {
    package = "graphite";
    modules = [
      {
        name = "GraphiteCore";
        kind = "swift";
        platforms = [ "target" ];
        swiftVersion = "6";
        swiftDefines = [ "FreeType" ];
      }
      {
        name = "GraphiteTasks";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "GraphiteCore" ];
        swiftVersion = "6";
        swiftDefines = [ "FreeType" ];
      }
      {
        name = "GraphiteMovieFile";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "GraphiteCore" ];
        swiftVersion = "6";
        swiftDefines = [ "FreeType" ];
      }
      {
        name = "GraphiteFiles";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "GraphiteCore" ];
        swiftVersion = "6";
        swiftDefines = [ "FreeType" ];
      }
      {
        name = "GraphiteResources";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "GraphiteCore" "GraphiteFiles" ];
        swiftVersion = "6";
        swiftDefines = [ "FreeType" ];
      }
      {
        name = "GraphiteAutomation";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "GraphiteCore" "GraphiteFiles" "GraphiteEvents" ];
        swiftVersion = "6";
        swiftDefines = [ "FreeType" ];
      }
      {
        name = "Graphite2D";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "GraphiteCore" "GraphiteFiles" "GraphiteResources" ];
        swiftVersion = "6";
        swiftDefines = [ "FreeType" ];
      }
      {
        name = "CQuickDraw";
        kind = "c";
        platforms = [ "target" ];
        exclude = [ "QuickDraw.exp" "QuickDraw.vers" ];
        hasLibrary = true;
        cDefines = [ "FreeType" ];
      }
      {
        name = "GraphiteQuickDrawABI";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "CQuickDraw" "GraphiteCore" "Graphite2D" "GraphiteText" ];
        swiftVersion = "6";
        swiftDefines = [ "FreeType" ];
      }
      {
        name = "GraphiteText";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "GraphiteCore" "Graphite2D" "FreeTypeSwift" ];
        swiftVersion = "6";
        swiftDefines = [ "FreeType" ];
      }
      {
        name = "GraphiteSound";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "GraphiteCore" ];
        swiftVersion = "6";
        swiftDefines = [ "FreeType" ];
      }
      {
        name = "GraphiteWindows";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "GraphiteCore" "Graphite2D" ];
        swiftVersion = "6";
        swiftDefines = [ "FreeType" ];
      }
      {
        name = "GraphiteMenus";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "GraphiteCore" ];
        swiftVersion = "6";
        swiftDefines = [ "FreeType" ];
      }
      {
        name = "GraphiteControls";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "GraphiteCore" "Graphite2D" ];
        swiftVersion = "6";
        swiftDefines = [ "FreeType" ];
      }
      {
        name = "GraphiteViews";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "GraphiteCore" "Graphite2D" ];
        swiftVersion = "6";
        swiftDefines = [ "FreeType" ];
      }
      {
        name = "GraphiteAppearance";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "GraphiteCore" "Graphite2D" ];
        swiftVersion = "6";
        swiftDefines = [ "FreeType" ];
      }
      {
        name = "GraphiteDialogs";
        kind = "swift";
        platforms = [ "target" ];
        deps = [
          "GraphiteCore"
          "GraphiteWindows"
          "GraphiteControls"
          "GraphiteResources"
          "GraphiteEvents"
        ];
        swiftVersion = "6";
        swiftDefines = [ "FreeType" ];
      }
      {
        name = "GraphiteDrawSprocket";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "GraphiteCore" "Graphite2D" ];
        swiftVersion = "6";
        swiftDefines = [ "FreeType" ];
      }
      {
        name = "GraphiteInputSprocket";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "GraphiteCore" "GraphiteEvents" ];
        swiftVersion = "6";
        swiftDefines = [ "FreeType" ];
      }
      {
        name = "GraphiteQuickTime";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "GraphiteCore" "Graphite2D" ];
        swiftVersion = "6";
        swiftDefines = [ "FreeType" ];
      }
      {
        name = "GraphiteCacaoRenderer";
        kind = "swift";
        platforms = [ "target" ];
        deps = [
          "GraphiteCore"
          "Graphite2D"
          "GraphiteWindows"
          "GraphiteControls"
          "GraphiteDialogs"
          "CacaoRender"
        ];
        swiftVersion = "6";
        swiftDefines = [ "FreeType" ];
      }
      {
        name = "GraphiteEvents";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "GraphiteCore" ];
        swiftVersion = "6";
        swiftDefines = [ "FreeType" ];
      }
      {
        name = "GraphiteMemory";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "GraphiteCore" ];
        swiftVersion = "6";
        swiftDefines = [ "FreeType" ];
      }
      {
        name = "GraphiteMixedMode";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "GraphiteCore" "GraphiteMemory" ];
        swiftVersion = "6";
        swiftDefines = [ "FreeType" ];
      }
      {
        name = "Graphite";
        kind = "swift";
        platforms = [ "target" ];
        deps = [
          "GraphiteCore"
          "GraphiteTasks"
          "GraphiteFiles"
          "GraphiteResources"
          "GraphiteAutomation"
          "Graphite2D"
          "GraphiteText"
          "GraphiteSound"
          "GraphiteWindows"
          "GraphiteMenus"
          "GraphiteControls"
          "GraphiteViews"
          "GraphiteAppearance"
          "GraphiteDialogs"
          "GraphiteEvents"
          "GraphiteDrawSprocket"
          "GraphiteInputSprocket"
          "GraphiteQuickTime"
        ];
        swiftVersion = "6";
        swiftDefines = [ "FreeType" ];
      }
    ];
  };
}
