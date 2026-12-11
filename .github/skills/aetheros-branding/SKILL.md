---
name: aetheros-branding
description: Apply consistent AetherOS branding to boot, live-session, and KDE Plasma configuration.
---

# AetherOS branding

Use this skill when changing distribution identity, boot menus, display-manager
appearance, wallpaper, or KDE Plasma defaults.

## Distribution identity

- Set user-facing identity to AetherOS in `/etc/os-release`, `/etc/lsb-release`,
  `/etc/issue`, and `/etc/hostname`; use `aetheros-live` as the live hostname.
- Set machine-readable fields consistently, including `ID=aetheros`. Keep
  compatibility metadata such as `ID_LIKE` when tools rely on it; do not globally
  replace repository names, package names, signing keys, or upstream kernel names.
- Use AetherOS wording in GRUB, Syslinux, systemd-boot, installer launchers, and
  live-session messages.

## Visual theme

- Use a dark interface with turquoise accent `#00E5FF` across boot artwork, SDDM,
  and KDE Plasma.
- Store KDE defaults under `airootfs/etc/skel/.config/` so the live user receives
  them. Keep user-owned settings overridable after first login.
- Keep wallpapers and generated splash artwork in source form where possible;
  regenerate derived images during the build rather than hand-editing binaries.
- Check the result in both the live desktop and installer, and ensure text remains
  legible at common laptop resolutions.
