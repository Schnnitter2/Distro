---
name: gaming-hardware-setup
description: Configure broad x86_64 laptop and desktop hardware support and gaming packages for AetherOS.
---

# AetherOS gaming and hardware setup

Use this skill when changing kernel, firmware, graphics, networking, audio, gaming,
or live-session packages and services.

## Hardware and drivers

- Target x86_64 PCs and laptops. Keep the CachyOS kernel and LTS kernel available;
  prefer the LTS kernel for the default live boot and retain a graphics compatibility
  boot option.
- Keep `[multilib]` enabled in every pacman configuration used to resolve packages.
- Include `linux-firmware`, `intel-ucode`, `amd-ucode`, `mesa`, `vulkan-intel`,
  `vulkan-radeon`, and the corresponding `lib32-mesa` and `lib32-vulkan-*` packages.
- Include NVIDIA support using the driver variant supported by the selected kernels
  and devices (`nvidia-dkms` or `nvidia-open-dkms`); include `dkms` and matching
  kernel headers when required. Do not install conflicting variants blindly. Keep
  an open-source graphics fallback where practical.
- Include `sof-firmware` for modern laptop audio and `power-profiles-daemon` for
  laptop power profiles. Preserve the relevant CachyOS hardware-detection tools.

## Gaming stack

Include `steam`, `gamemode`, `lib32-gamemode`, `mangohud`, and `gamescope`. Verify
that all package names resolve in the enabled CachyOS/Arch repositories and that
Steam's 32-bit dependencies are available from `[multilib]`.

## Live session and installer

- Enable `NetworkManager.service` and `bluetooth.service`; provide the Plasma
  NetworkManager widget so users can connect and test the network in the live
  desktop.
- Use SDDM for the KDE Plasma live session. Enable one display manager only.
- Create a live user with passwordless sudo only in the ephemeral live image; do
  not carry that policy into the installed system.
- Provide a visible Calamares launcher and preserve the online-install path.
  Verify that the installer can see disks and complete an installation in a VM
  before calling the ISO release-ready.
