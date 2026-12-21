# The Swift packages built from the recipes in this directory, in the order
# they build in.
self: {
  swift-system = self.callPackage ./swift-system.nix { };
  swift-asn1 = self.callPackage ./swift-asn1.nix { };
  swift-collections = self.callPackage ./swift-collections.nix { };
  swift-log = self.callPackage ./swift-log.nix { };
  swift-argument-parser = self.callPackage ./swift-argument-parser.nix { };
  swift-crypto = self.callPackage ./swift-crypto.nix { };
  swift-certificates = self.callPackage ./swift-certificates.nix { };
  swift-subprocess = self.callPackage ./swift-subprocess.nix { };
  swift-binary-parsing = self.callPackage ./swift-binary-parsing.nix { };
  swift-math = self.callPackage ./swift-math.nix { };
  swift-zlib = self.callPackage ./swift-zlib.nix { };
  swift-jpeg = self.callPackage ./swift-jpeg.nix { };
  swift-png = self.callPackage ./swift-png.nix { };
  swift-freetype = self.callPackage ./swift-freetype.nix { };
  swift-harfbuzz = self.callPackage ./swift-harfbuzz.nix { };
  swift-fontconfig = self.callPackage ./swift-fontconfig.nix { };
  swift-text = self.callPackage ./swift-text.nix { };
  swift-cairo = self.callPackage ./swift-cairo.nix { };
  silica = self.callPackage ./silica.nix { };
  swift-socket = self.callPackage ./swift-socket.nix { };
  swift-dbus = self.callPackage ./swift-dbus.nix { };
  swift-netlink = self.callPackage ./swift-netlink.nix { };
  swift-hardware = self.callPackage ./swift-hardware.nix { };
  swift-bluetooth = self.callPackage ./swift-bluetooth.nix { };
  swift-coremodel = self.callPackage ./swift-coremodel.nix { };
  swift-sqlite = self.callPackage ./swift-sqlite.nix { };
  swift-coremodel-sqlite = self.callPackage ./swift-coremodel-sqlite.nix { };
  swift-graphite = self.callPackage ./swift-graphite.nix { };
  swift-media = self.callPackage ./swift-media.nix { };
  swift-scene = self.callPackage ./swift-scene.nix { };
  swift-sprite = self.callPackage ./swift-sprite.nix { };
  cacao = self.callPackage ./cacao.nix { };
}
