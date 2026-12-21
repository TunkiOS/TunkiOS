# swift-media: MediaCore, the codecs, MediaFiles and MediaPlayback, over FFmpeg.
{ mkSwiftCMakePackage, fetchFromGitHub }:

mkSwiftCMakePackage {
  pname = "swift-media";
  version = "unstable-33b5371bac";
  src = fetchFromGitHub {
    owner = "PureSwift";
    repo = "Media";
    rev = "33b5371bac2a8077dcbfe80b78a2600bb5f7bd71";
    hash = "sha256-E6ksJvCqoSZdMgeRrDokp7tWuwBG0zxJJXpuQ1u9MHg=";
  };
  cmakeFlags = [ "-DMEDIA_BUILD_SDL=OFF" "-DMEDIA_BUILD_AVFOUNDATION=OFF" ];
}
