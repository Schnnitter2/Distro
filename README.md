# AetherOS

AetherOS is an x86_64 live Linux image based on CachyOS and Arch Linux. Boot from USB
to try KDE Plasma and check Wi-Fi/internet before installing to disk with Calamares.
The [AetherOS logo](./AetherOS.png) is used for the live wallpaper and boot artwork.

## Features

- CachyOS main and LTS kernels, with LTS as the default live kernel
- KDE Plasma, SDDM, NetworkManager, Bluetooth, and live-user auto-login
- Calamares installer launcher and a separate internet-check shortcut
- GRUB or systemd-boot for UEFI, selected per build; Syslinux for legacy BIOS
- Steam, GameMode, Gamescope, MangoHud, and Mesa/Vulkan graphics packages
- Guest support for QEMU/KVM (VirtIO, SPICE, QEMU agent), VirtualBox, VMware, and
  Hyper-V
- AetherOS dark KDE defaults with turquoise accents

The profile targets x86_64 PCs and laptops. Hardware support still depends on device
firmware and driver availability; Secure Boot is not currently configured. Celestia
shell is not bundled yet because it is not available in the enabled official
CachyOS/Arch repositories.

## Current installation limitation

The live session is branded AetherOS, but the installer currently uses CachyOS's
upstream online Calamares profile and package choices. It therefore does not yet
install a fully AetherOS-branded target system; its installed bootloader choice is
also separate from the bootloader used to start the ISO. A custom AetherOS Calamares
profile and target-system branding/package layer are still required before describing
disk installation as release-ready.

## Build ISO in GitHub Actions

Do not run the full ISO build in Codespaces; the live root filesystem and ISO need
substantial temporary disk space. Push to `main` for an automatic GRUB build, or open
**Actions → Build AetherOS ISO → Run workflow** and select `grub` or `systemd-boot`.
The workflow uses an `ubuntu-24.04` runner and a privileged Arch Linux Docker
container, then uploads the ISO, package manifest, and `SHA256SUMS.txt` as the
`aetheros-iso` artifact.

Push a version tag such as `v0.1.0` to create a GitHub Release. Tags containing a
suffix such as `v0.1.0-alpha.1` are published as prereleases. Release ISOs larger
than GitHub's per-asset limit are split into numbered parts; the release includes
reassembly instructions and checksums.

For a VM smoke test, boot the ISO without installing first. Check desktop resolution,
mouse integration, clipboard/SPICE agent, network access, and the Calamares launcher.
Use VirtIO devices with SPICE for QEMU/KVM; VirtualBox Guest Additions, VMware Tools,
and Hyper-V guest services are also included.

## Download and write a USB

Download the ISO and `SHA256SUMS.txt` from the same GitHub Actions artifact or release
to your computer first; do not copy the ISO as a regular file onto the USB. For a split
release, download every ISO part and follow its `README.txt` to reassemble the image
before checking it. On Linux, verify with:

```sh
sha256sum -c SHA256SUMS.txt
```

The ISO is a hybrid image with BIOS/MBR and UEFI/GPT boot support; do not create or
format USB partitions first. Write the image to the **whole USB device**, not a
partition such as `/dev/sdX1`. Identify the device carefully with `lsblk` because
writing it erases that device. Unmount any USB partitions that the desktop mounted.
For example:

```sh
sudo dd if=aetheros.iso of=/dev/sdX bs=4M status=progress conv=fsync
```

Replace `/dev/sdX` with the verified USB device. Alternatively, use Etcher or Rufus
and select DD mode. Boot the USB in UEFI or legacy BIOS mode; Secure Boot is not
configured. The standard menu entry boots the CachyOS LTS kernel. If the screen stays
blank or graphics fail, reboot and select **graphics compatibility mode**.
The CachyOS DRM waiter normally gives graphics drivers 60 seconds; AetherOS extends
that wait to 180 seconds before treating driver initialization as failed.

After the kernel and initramfs start, Archiso finds and mounts the ISO from the USB,
then starts the live system and KDE. `copytoram=auto` copies the image into RAM only
when there is enough memory, so keep the USB connected unless you know copying
completed. Use **Install AetherOS** from the live desktop to start Calamares;
installation to disk requires working network access. Review the selected target disk
and partition/format choices carefully; installing can erase existing data.

## Local checks

Run `make test` for shell syntax and profile consistency checks. To build locally
instead of using Actions, `make build` requires Docker or a configured CachyOS host
and significant free disk space.