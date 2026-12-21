# swift-log from apple/swift-log at 1.18.0, as PureDarwin frameworks and libraries.
# Written by scripts/gen-swift-package-recipes.py from the package's manifest: regenerate it rather than editing it.
{ mkSwiftPackage, fetchFromGitHub }:

mkSwiftPackage {
  pname = "swift-log";
  version = "1.18.0";
  src = fetchFromGitHub {
    owner = "apple";
    repo = "swift-log";
    rev = "a8e21d20ba39cdcbd148faf0ea78c7c28206449c";
    hash = "sha256-lw+ivOoDLyxKS1oaU2zFKqEDd9Ao3oQZSrsgcY+0yJQ=";
  };
  swiftDependencies = [  ];
  cLibraries = [  ];
  spec = {
    package = "swift-log";
    modules = [
      {
        name = "Logging";
        kind = "swift";
        platforms = [ "target" ];
        exclude = [ "CMakeLists.txt" ];
        swiftVersion = "6";
        upcomingFeatures = [
          "ExistentialAny"
          "MemberImportVisibility"
          "InternalImportsByDefault"
          "NonisolatedNonsendingByDefault"
        ];
        swiftUnsafeFlags = [ "-Xfrontend" "-require-explicit-sendable" ];
      }
      {
        name = "InMemoryLogging";
        kind = "swift";
        platforms = [ "target" ];
        exclude = [ "CMakeLists.txt" ];
        deps = [ "Logging" ];
        swiftVersion = "6";
        upcomingFeatures = [
          "ExistentialAny"
          "MemberImportVisibility"
          "InternalImportsByDefault"
          "NonisolatedNonsendingByDefault"
        ];
        swiftUnsafeFlags = [ "-Xfrontend" "-require-explicit-sendable" ];
      }
    ];
  };
}
