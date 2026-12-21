# swift-subprocess: Subprocess.
{ mkSwiftCMakePackage, fetchFromGitHub, swift-system }:

mkSwiftCMakePackage {
  pname = "swift-subprocess";
  version = "1.0.3";
  src = fetchFromGitHub {
    owner = "swiftlang";
    repo = "swift-subprocess";
    rev = "1.0.3";
    hash = "sha256-YX1NiNHDxP7RgZ9PbDjDTvJeZ5iQ26j37TfGh4Vy25k=";
  };
  swiftDependencies = [ swift-system ];
  cmakeFlags = [ "-DSubprocess_VENDOR_DEPENDENCIES=OFF" ];
  installFromBuildDir = true;
  cModuleDirs = [ "_SubprocessCShims:Sources/_SubprocessCShims/include" ];
}
