---
name: archiso-builder
description: Build and validate AetherOS Archiso images using the CachyOS base.
---

# AetherOS Archiso builder

Use this skill when editing the Archiso profile, its build scripts, or the container
used to create AetherOS ISO images.

## Required rules

1. `profiledef.sh` must select exactly one UEFI boot mode. Read `BOOTLOADER` and
   accept `grub` or `systemd-boot`; pair the selection with `bios.syslinux`.
   Never enable both `uefi.grub` and `uefi.systemd-boot` in the same profile:
   `mkarchiso` rejects that combination. Keep GRUB as the default unless asked
   otherwise.
2. Before running `mkarchiso`, the Arch build container must initialize its
   pacman keyring, import the official CachyOS signing key
   `882DCFE48E2051D48E2562ABF3B607488DB35A47`, verify its full fingerprint against
   an official CachyOS source, and locally sign it. Do not weaken `SigLevel`, use
   `TrustAll`, or disable package signature checks.
3. Keep all invoked helper scripts present and executable in Git (`100755`),
   including `buildiso.sh`, `util.sh`, and the `util-*.sh` helpers. Check both file
   existence and executable mode when changing the build process.

## Build and verification

- Build with `make build`; choose `make build BOOTLOADER=systemd-boot` for the
  alternate UEFI loader.
- Run `make test` before building. Validate the selected boot mode with
  `mkarchiso`, then verify the generated ISO, package manifest, and checksum.
- Keep generated ISO files and build directories out of Git.
- Preserve the upstream CachyOS attribution and license notices when changing
  imported profile files.
