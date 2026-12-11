#!/usr/bin/env bash
# shellcheck disable=SC2034

iso_name="aetheros"
iso_label="AETHEROS_$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y%m)"
iso_publisher="AetherOS Project"
iso_application="AetherOS Live Installer"
iso_version="$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y.%m.%d)"
install_dir="arch"
case "${BOOTLOADER:-grub}" in
  grub)
    bootmodes=('bios.syslinux' 'uefi.grub')
    ;;
  systemd-boot)
    bootmodes=('bios.syslinux' 'uefi.systemd-boot')
    ;;
  *)
    printf 'Unsupported BOOTLOADER: %s\n' "${BOOTLOADER}" >&2
    exit 1
    ;;
esac
arch="x86_64"
pacman_conf="pacman.conf"
airootfs_image_type="squashfs"
airootfs_image_tool_options=('-comp' 'xz' '-Xbcj' 'x86' '-b' '1M' '-Xdict-size' '1M')
file_permissions=(
  ["/etc/shadow"]="0:0:400"
  ["/etc/gshadow"]="0:0:400"
  ["/root"]="0:0:750"
  ["/etc/polkit-1/rules.d"]="0:0:750"
  ["/etc/sudoers.d"]="0:0:750"
  ["/etc/sudoers.d/g_wheel"]="0:0:440"
  ["/root/.automated_script.sh"]="0:0:755"
  ["/root/.gnupg"]="0:0:700"
  ["/usr/local/bin/choose-mirror"]="0:0:755"
  ["/usr/local/bin/dmcheck"]="0:0:755"
  ["/usr/local/bin/calamares-online.sh"]="0:0:755"
  ["/usr/local/bin/remove-nvidia"]="0:0:755"
  ["/usr/local/bin/removeun"]="0:0:755"
  ["/usr/local/bin/removeun-online"]="0:0:755"
  ["/usr/local/bin/prepare-live-desktop.sh"]="0:0:755"
  ["/usr/local/bin/pkexec-wrapper"]="0:0:755"
  ["/usr/local/bin/aetheros-installer"]="0:0:755"
  ["/usr/local/bin/aetheros-first-login"]="0:0:755"
  ["/etc/skel/Desktop/Install AetherOS.desktop"]="1000:1000:755"
  ["/etc/skel/Desktop/Check Internet.desktop"]="1000:1000:755"
)
