# The Swift packages built from the recipes in this directory, as a scope over
# the PureDarwin package set. Each recipe builds its package with the
# package's own CMake build (mk-swift-cmake-package.nix), and finds the
# recipes of the packages it imports by name.
{ lib, pkgs, newScope
, cairoNox, fontconfig, freetype2, harfbuzzNox, libpng, zlib, sqlite, ffmpeg
, pixman, expat, libdrmAmdgpu, glib, pcre2, libffi
}:

lib.makeScope newScope (self: {
  mkSwiftCMakePackage = args: self.callPackage ./mk-swift-cmake-package.nix ({
    stdenv = pkgs.stdenvNoCC;
    cmake = pkgs.cmake;
    ninja = pkgs.ninja;
    pkg-config = pkgs.pkg-config;
    ldid = pkgs.ldid;
    swiftHostXML = pkgs.libxml2_13;
    swiftHostClang = pkgs.llvmPackages.clang;
    swiftHostLibc = pkgs.glibc;
    # The C libraries the packages' modules wrap, and those their pkg-config
    # files require: glib, pcre2 and libffi for harfbuzz.pc's glib-2.0.
    cLibraries = [
      cairoNox fontconfig freetype2 harfbuzzNox libpng zlib sqlite ffmpeg
      pixman expat libdrmAmdgpu glib pcre2 libffi
    ];
  } // args);
  # Every package's libraries in one tree, as CI builds them.
  all = pkgs.symlinkJoin {
    name = "puredarwin-swift-packages";
    paths = lib.attrValues (import ./packages.nix self);
  };
} // import ./packages.nix self)
