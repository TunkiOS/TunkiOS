# The Swift packages built from the recipes in this directory, as a scope over
# the PureDarwin package set: each recipe finds the recipes of the packages it
# imports by their identity, and the C libraries its system library targets
# name in `c` (the scope's own names would otherwise hide those of the same
# name, such as cairo).
{ lib, pkgs, newScope
, cairoNox, fontconfig, freetype2, harfbuzzNox, dbusNox, libpng, zlib, sqlite, ffmpeg
}:

lib.makeScope newScope (self: {
  # A recipe's own arguments; the toolchain comes from the package set.
  mkSwiftPackage = args: self.callPackage ./mk-swift-package.nix ({
    stdenv = pkgs.stdenvNoCC;
    python3 = pkgs.python3;
    pkg-config = pkgs.pkg-config;
    swiftHostXML = pkgs.libxml2_13;
    swiftHostClang = pkgs.llvmPackages.clang;
    swiftHostLibc = pkgs.glibc;
  } // args);
  c = { inherit cairoNox fontconfig freetype2 harfbuzzNox dbusNox libpng zlib sqlite ffmpeg; };
  # Every package's frameworks and libraries in one tree, as CI builds them.
  all = pkgs.symlinkJoin {
    name = "puredarwin-swift-packages";
    paths = lib.attrValues (import ./packages.nix self);
  };
} // import ./packages.nix self)
