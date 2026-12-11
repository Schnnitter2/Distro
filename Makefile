PROFILE := desktop
BOOTLOADER ?= grub

.PHONY: deps build test clean

deps:
	@if command -v pacman >/dev/null 2>&1; then \
		sudo pacman -Syu --needed archiso mkinitcpio-archiso git squashfs-tools grub imagemagick librsvg libwebp; \
	elif command -v docker >/dev/null 2>&1; then \
		docker build -t aetheros-iso-builder -f Dockerfile .; \
	else \
		echo "Install Arch Linux build dependencies or Docker." >&2; exit 1; \
	fi

build:
	@if command -v pacman >/dev/null 2>&1; then \
		bash scripts/generate-assets.sh && sudo env BOOTLOADER=$(BOOTLOADER) ./buildiso.sh -p $(PROFILE) -v -w; \
	elif command -v docker >/dev/null 2>&1; then \
		docker build -t aetheros-iso-builder -f Dockerfile . && \
		docker run --rm --privileged --network host -e USER=root -e BOOTLOADER=$(BOOTLOADER) \
			-v "$(CURDIR):/src" -w /src aetheros-iso-builder \
			bash -c 'bash scripts/generate-assets.sh && ./buildiso.sh -p $(PROFILE) -v -w'; \
	else \
		echo "Build on Arch Linux or install Docker." >&2; exit 1; \
	fi

test:
	bash -n buildiso.sh archiso/profiledef.sh util-*.sh scripts/*.sh \
		archiso/airootfs/root/.automated_script.sh \
		archiso/airootfs/usr/local/bin/*
	bash scripts/check-profile.sh

clean:
	rm -rf build out
