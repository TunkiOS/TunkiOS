# swift-scene from PureSwift/swift-scene at unstable-a211d94964, as PureDarwin frameworks and libraries.
# Written by scripts/gen-swift-package-recipes.py from the package's manifest: regenerate it rather than editing it.
{ mkSwiftPackage, fetchFromGitHub, swift-binary-parsing, swift-jpeg, swift-math, swift-png, swift-zlib }:

mkSwiftPackage {
  pname = "swift-scene";
  version = "unstable-a211d94964";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "swift-scene";
    rev = "a211d9496400120d8ed0c8ad7ba2737acf2c8aff";
    hash = "sha256-1hu5WTO5BWQ8ta2Bvii5ABENeSWRMEM6rd/ZN3cPCsM=";
  };
  swiftDependencies = [ swift-binary-parsing swift-jpeg swift-math swift-png swift-zlib ];
  cLibraries = [  ];
  spec = {
    package = "swift-scene";
    modules = [
      {
        name = "SceneCore";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "SwiftMath" ];
        swiftVersion = "6";
        upcomingFeatures = [ "ExistentialAny" "MemberImportVisibility" ];
      }
      {
        name = "SceneGraph";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "SceneCore" ];
        swiftVersion = "6";
        upcomingFeatures = [ "ExistentialAny" "MemberImportVisibility" ];
      }
      {
        name = "SceneFormats";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "SceneCore" "SceneGraph" "PNG" "Zlib" "JPEG" "BinaryParsing" ];
        swiftVersion = "6";
        upcomingFeatures = [ "ExistentialAny" "MemberImportVisibility" ];
      }
      {
        name = "SceneUSD";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "SceneCore" "SceneGraph" "SceneFormats" "BinaryParsing" ];
        swiftVersion = "6";
        upcomingFeatures = [ "ExistentialAny" "MemberImportVisibility" ];
      }
      {
        name = "SceneUSDKit";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "SceneUSD" ];
        swiftVersion = "6";
        upcomingFeatures = [ "ExistentialAny" "MemberImportVisibility" ];
      }
      {
        name = "USDKit";
        kind = "swift";
        platforms = [ "target" ];
        swiftVersion = "6";
        upcomingFeatures = [ "ExistentialAny" "MemberImportVisibility" ];
      }
      {
        name = "SceneModel";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "SceneCore" "SceneFormats" "SceneUSD" ];
        swiftVersion = "6";
        upcomingFeatures = [ "ExistentialAny" "MemberImportVisibility" ];
      }
      {
        name = "SceneModelGraph";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "SceneModel" "SceneGraph" ];
        swiftVersion = "6";
        upcomingFeatures = [ "ExistentialAny" "MemberImportVisibility" ];
      }
      {
        name = "SceneQuickDraw3D";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "SceneCore" "SceneGraph" "SceneFormats" ];
        swiftVersion = "6";
        upcomingFeatures = [ "ExistentialAny" "MemberImportVisibility" ];
      }
      {
        name = "CQuickDraw3D";
        kind = "c";
        platforms = [ "target" ];
        exclude = [ "QuickDraw3D.exp" "QuickDraw3D.vers" ];
        hasLibrary = true;
        cDefines = [ ];
      }
      {
        name = "ScenePhysics";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "SceneCore" "SceneGraph" "Physics3D" ];
        swiftVersion = "6";
        upcomingFeatures = [ "ExistentialAny" "MemberImportVisibility" ];
      }
      {
        name = "Physics3D";
        kind = "swift";
        platforms = [ "target" ];
        exclude = [ "PHASES.md" ];
        deps = [ "SwiftMath" ];
        swiftVersion = "6";
        upcomingFeatures = [ "ExistentialAny" "MemberImportVisibility" ];
      }
      {
        name = "SceneGL";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "SceneCore" ];
        swiftVersion = "6";
        upcomingFeatures = [ "ExistentialAny" "MemberImportVisibility" ];
      }
      {
        name = "SceneArchive";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "SceneCore" "SceneGraph" "BinaryParsing" ];
        swiftVersion = "6";
        upcomingFeatures = [ "ExistentialAny" "MemberImportVisibility" ];
      }
    ];
  };
}
