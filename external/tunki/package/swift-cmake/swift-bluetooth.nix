# swift-bluetooth: Bluetooth and BluetoothGATT.
{ mkSwiftCMakePackage, fetchFromGitHub }:

mkSwiftCMakePackage {
  pname = "swift-bluetooth";
  version = "unstable-29356ae136";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "Bluetooth";
    rev = "29356ae13675ab49e01c5b0e489cbf600a360526";
    hash = "sha256-O50SjWlurIyWTDci91uvDuHKuKI01ycvZDkpTF0Ejos=";
  };
  # Bluetooth's CMake build would run its generator through SwiftPM: build
  # it for the build machine instead, and take the definitions it writes.
  preConfigure = ''
    cmake -DGENERATED_DIR=$work/generated -DHOST_BUILD_DIR=$work/generator \
      -DBLUETOOTH_SOURCE_DIR=$PWD -DHOST_SWIFT_COMPILER=$hostSwiftc \
      "-DHOST_SWIFT_FLAGS=$hostSwiftFlags" -P ${./generate-bluetooth.cmake}
    extra_cmake_flags=-DBLUETOOTH_GENERATED_DIR=$work/generated
  '';
}
