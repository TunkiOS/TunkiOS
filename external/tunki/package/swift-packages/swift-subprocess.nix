# swift-subprocess from swiftlang/swift-subprocess at 1.0.3, as PureDarwin frameworks and libraries.
# Written by scripts/gen-swift-package-recipes.py from the package's manifest: regenerate it rather than editing it.
{ mkSwiftPackage, fetchFromGitHub }:

mkSwiftPackage {
  pname = "swift-subprocess";
  version = "1.0.3";
  src = fetchFromGitHub {
    owner = "swiftlang";
    repo = "swift-subprocess";
    rev = "dda3085728cb1601941269d1a0c152718ea98715";
    hash = "sha256-YX1NiNHDxP7RgZ9PbDjDTvJeZ5iQ26j37TfGh4Vy25k=";
  };
  swiftDependencies = [  ];
  cLibraries = [  ];
  spec = {
    package = "swift-subprocess";
    modules = [
      {
        name = "Subprocess";
        kind = "swift";
        platforms = [ "target" ];
        path = "Sources/Subprocess";
        exclude = [ "CMakeLists.txt" ];
        deps = [ "_SubprocessCShims" ];
        swiftVersion = "6";
        swiftDefines = [ "SUBPROCESS_ASYNCIO_KQUEUE" "SubprocessFoundation" ];
        experimentalFeatures = [ "StrictConcurrency" "Lifetimes" ];
        upcomingFeatures = [
          "NonisolatedNonsendingByDefault"
          "ExistentialAny"
          "MemberImportVisibility"
          "InternalImportsByDefault"
        ];
      }
      {
        name = "_SubprocessCShims";
        kind = "c";
        platforms = [ "target" ];
        path = "Sources/_SubprocessCShims";
        exclude = [ "CMakeLists.txt" ];
        hasLibrary = true;
        cDefines = [ "SubprocessFoundation" ];
      }
    ];
  };
}
