# Usage: make [CONFIG=amd64-uefi] [prepare|image|vm|clean]
CONFIG ?= amd64-uefi
O ?= output/$(CONFIG)
CONF = configs/$(CONFIG).conf

.PHONY: image prepare vm clean
image: prepare
	scripts/build.sh $(CONF) $(O)

prepare:
	scripts/prepare.sh $(CONF) $(O)

vm: image
	nix run $(O)/base#vm

clean:
	rm -rf output
