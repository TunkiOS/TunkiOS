# The Swift packages built from recipes in this directory, by identity.
# Written by scripts/gen-swift-package-recipes.py: regenerate it rather than editing it.
self: {
    bluetooth = self.callPackage ./bluetooth.nix { };
    cacao = self.callPackage ./cacao.nix { };
    cairo = self.callPackage ./cairo.nix { };
    coremodel = self.callPackage ./coremodel.nix { };
    coremodel-sqlite = self.callPackage ./coremodel-sqlite.nix { };
    dbus = self.callPackage ./dbus.nix { };
    fontconfig = self.callPackage ./fontconfig.nix { };
    graphite = self.callPackage ./graphite.nix { };
    media = self.callPackage ./media.nix { };
    netlink = self.callPackage ./netlink.nix { };
    silica = self.callPackage ./silica.nix { };
    socket = self.callPackage ./socket.nix { };
    sqlite = self.callPackage ./sqlite.nix { };
    swift-argument-parser = self.callPackage ./swift-argument-parser.nix { };
    swift-asn1 = self.callPackage ./swift-asn1.nix { };
    swift-binary-parsing = self.callPackage ./swift-binary-parsing.nix { };
    swift-certificates = self.callPackage ./swift-certificates.nix { };
    swift-collections = self.callPackage ./swift-collections.nix { };
    swift-crypto = self.callPackage ./swift-crypto.nix { };
    swift-freetype = self.callPackage ./swift-freetype.nix { };
    swift-hardware = self.callPackage ./swift-hardware.nix { };
    swift-harfbuzz = self.callPackage ./swift-harfbuzz.nix { };
    swift-http-types = self.callPackage ./swift-http-types.nix { };
    swift-jpeg = self.callPackage ./swift-jpeg.nix { };
    swift-log = self.callPackage ./swift-log.nix { };
    swift-math = self.callPackage ./swift-math.nix { };
    swift-png = self.callPackage ./swift-png.nix { };
    swift-scene = self.callPackage ./swift-scene.nix { };
    swift-sprite = self.callPackage ./swift-sprite.nix { };
    swift-sqlcipher = self.callPackage ./swift-sqlcipher.nix { };
    swift-subprocess = self.callPackage ./swift-subprocess.nix { };
    swift-syntax = self.callPackage ./swift-syntax.nix { };
    swift-system = self.callPackage ./swift-system.nix { };
    swift-text = self.callPackage ./swift-text.nix { };
    swift-zlib = self.callPackage ./swift-zlib.nix { };
    webkit = self.callPackage ./webkit.nix { };
}
