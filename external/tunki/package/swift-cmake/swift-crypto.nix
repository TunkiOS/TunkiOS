# swift-crypto: CryptoExtras, over the system's CryptoKit.
#
# The system's CryptoKit.framework is built from these same sources, so the
# Crypto module here is what the package builds on macOS: a re-export of
# CryptoKit. Only CryptoExtras, and the BoringSSL it uses, are compiled.
{ mkSwiftCMakePackage, fetchFromGitHub, swift-asn1 }:

mkSwiftCMakePackage {
  pname = "swift-crypto";
  version = "5.4.0";
  src = fetchFromGitHub {
    owner = "apple";
    repo = "swift-crypto";
    rev = "5.4.0";
    hash = "sha256-lQl8eHt5hJyGo+jrwVBGFInLAcSTuPLsmNX9LcL4t8o=";
  };
  swiftDependencies = [ swift-asn1 ];
  # BoringSSL's C++ throws nothing and needs no type information, as CryptoKit builds it, and the
  # Swift linker does not add the C++ runtime it still uses
  cmakeFlags = [
    "-DCMAKE_CXX_FLAGS=-Wno-everything -fno-exceptions -fno-rtti"
    "-DCMAKE_SHARED_LINKER_FLAGS=-lc++"
  ];
  installFromBuildDir = true;
  cModuleDirs = [
    "CCryptoBoringSSL:Sources/CCryptoBoringSSL/include"
  ];
  cmakePackage = "SwiftCrypto";
  cmakeTargets = [
    "Crypto=Crypto"
    "CryptoExtras=CryptoExtras"
    "_CryptoExtras=CryptoExtras"
  ];
  preConfigure = ''
    # Crypto: the re-export of CryptoKit, and nothing else
    echo '@_exported import CryptoKit' > Sources/Crypto/CryptoKit.swift
    cat > Sources/Crypto/CMakeLists.txt <<'EOF'
    add_library(Crypto "CryptoKit.swift")
    set_target_properties(Crypto PROPERTIES
      INTERFACE_INCLUDE_DIRECTORIES ''${CMAKE_Swift_MODULE_DIRECTORY})
    _install_target(Crypto)
    set_property(GLOBAL APPEND PROPERTY SWIFT_CRYPTO_EXPORTS Crypto)
    EOF
    # XKCP is Crypto's SHA-3, which CryptoKit has
    sed -i -e '/add_subdirectory(CXKCP)/d' -e '/add_subdirectory(CXKCPShims)/d' \
      Sources/CMakeLists.txt

    # Foundation, as on macOS: it brings in Darwin, which memset_s is from
    find Sources/CryptoExtras Sources/CryptoBoringWrapper -name '*.swift' \
      -exec sed -i 's/^#if canImport(FoundationEssentials)$/#if false/' {} +
  '';
}
