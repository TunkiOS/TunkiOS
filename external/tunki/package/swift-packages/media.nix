# media from PureSwift/Media at unstable-e322ef0e0b, as PureDarwin frameworks and libraries.
# Written by scripts/gen-swift-package-recipes.py from the package's manifest: regenerate it rather than editing it.
{ mkSwiftPackage, fetchFromGitHub, c }:

mkSwiftPackage {
  pname = "media";
  version = "unstable-e322ef0e0b";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "Media";
    rev = "e322ef0e0b7a89fcd9389ff853b17867d3acfb48";
    hash = "sha256-X/jOWY6IMvZ4Qot2LjHJHpCG5pVRzQxJGAXFMIWFrRo=";
  };
  swiftDependencies = [  ];
  cLibraries = [ c.ffmpeg ];
  spec = {
    package = "media";
    modules = [
      {
        name = "MIDI";
        kind = "swift";
        platforms = [ "target" ];
        swiftVersion = "6";
      }
      {
        name = "MediaCore";
        kind = "swift";
        platforms = [ "target" ];
        swiftVersion = "6";
      }
      {
        name = "PixelBuffers";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "MediaCore" ];
        swiftVersion = "6";
      }
      {
        name = "CFFmpeg";
        kind = "system";
        platforms = [ "target" ];
        pkgConfig = "libavcodec";
      }
      {
        name = "CFFmpegScale";
        kind = "system";
        platforms = [ "target" ];
        pkgConfig = "libswscale";
      }
      {
        name = "VideoCodec";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "MediaCore" "PixelBuffers" "CFFmpeg" "CFFmpegScale" ];
        swiftVersion = "6";
      }
      {
        name = "CFFmpegResample";
        kind = "system";
        platforms = [ "target" ];
        pkgConfig = "libswresample";
      }
      {
        name = "CFFmpegFilter";
        kind = "system";
        platforms = [ "target" ];
        pkgConfig = "libavfilter";
      }
      {
        name = "AudioCodec";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "MediaCore" "CFFmpeg" "CFFmpegResample" "CFFmpegFilter" ];
        swiftVersion = "6";
      }
      {
        name = "CFFmpegFormat";
        kind = "system";
        platforms = [ "target" ];
        pkgConfig = "libavformat";
      }
      {
        name = "MediaFiles";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "MediaCore" "CFFmpegFormat" ];
        swiftVersion = "6";
      }
      {
        name = "MediaPlayback";
        kind = "swift";
        platforms = [ "target" ];
        deps = [ "MediaCore" "MediaFiles" "VideoCodec" "AudioCodec" ];
        swiftVersion = "6";
      }
    ];
  };
}
