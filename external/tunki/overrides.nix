# Packages this tree builds in place of the base's, for the x86_64 target.
# Each entry takes the finished package set, so it can use any other package.
#
# The Swift standard library and runtime are not overridden here: the base's
# own recipe builds them from swift.org's sources, which the base's tunki
# branch moves to Swift 6.4.4, applying TunkiOS/frameworks' runtime patches
# (tunki/frameworks/Scripts/swift-runtime-*.patch).
{ lib, pkgs }:
self:
let
  frameworks = ./frameworks;
  daemons = ./daemons;
in
{
  # swiftui = self.callPackage ./package/swiftui.nix { src = frameworks + "/SwiftUI"; };
  # The Swift packages the frameworks and apps import, one recipe each, built
  # with each package's own CMake build.
  swiftPackages = self.callPackage ./package/swift-cmake { inherit pkgs; };
  swift-packages = self.swiftPackages.all;
  # SpriteKit from the frameworks repository, over swift-sprite's recipe.
  spritekit = self.callPackage ./package/spritekit.nix {
    stdenv = pkgs.stdenvNoCC;
    inherit frameworks;
    swiftHostXML = pkgs.libxml2_13;
    ldid = pkgs.ldid;
    swiftSprite = self.swiftPackages.swift-sprite;
  };
} // lib.optionalAttrs (builtins.pathExists (daemons + "/bluetoothd")) {
  bluetooth = self.callPackage ./package/bluetoothd.nix {
    stdenv = pkgs.stdenvNoCC;
    inherit daemons frameworks;
    swiftHostXML = pkgs.libxml2_13;
    swiftHostClang = pkgs.llvmPackages.clang;
    swiftHostLibc = pkgs.glibc;
    ninja = pkgs.ninja;
    platformSource = ./platform;
    platform = self.callPackage ./package/bluetooth-pal.nix {
      stdenv = pkgs.stdenvNoCC;
      src = ./platform;
      cmake = pkgs.cmake;
      ldid = pkgs.ldid;
    };
    cmake = pkgs.cmake;
    ldid = pkgs.ldid;
  };
}
