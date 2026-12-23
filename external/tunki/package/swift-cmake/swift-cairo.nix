# swift-cairo: Cairo, over cairo.
{ mkSwiftCMakePackage, fetchFromGitHub, swift-fontconfig, swift-freetype }:

mkSwiftCMakePackage {
  pname = "swift-cairo";
  version = "unstable-216c1d9af6";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "Cairo";
    rev = "216c1d9af645349a07debce3284b2a6ccf947f23";
    hash = "sha256-Y9U8KBCPmGJBGw0GTpFbfrEO7I294wPW/Tb0dEPSGp8=";
  };
  swiftDependencies = [ swift-fontconfig swift-freetype ];
  # cairo-ft.h includes <ft2build.h> and <fontconfig/fontconfig.h>: fontconfig's include
  # directory is the one that holds fontconfig/
  cIncludeDirs = [ "freetype2" "fontconfig/.." ];
  # QuickLook.swift is the debugger's image preview of a surface, over AppKit, which the package SDK does not have
  preConfigure = ''
    rm Sources/Cairo/QuickLook.swift
  '';
}
