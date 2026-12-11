#!/usr/bin/env bash
set -euo pipefail

profile_dir="archiso"
packages_file="${profile_dir}/packages_desktop.x86_64"
extras_file="${profile_dir}/packages_extras.x86_64"

test -s AetherOS.png

for required in \
    "${packages_file}" \
    "${extras_file}" \
    "${profile_dir}/pacman.conf" \
    "${profile_dir}/grub/grub.cfg" \
    "${profile_dir}/efiboot/loader/entries/01-archiso-linux.conf" \
    "${profile_dir}/efiboot/loader/entries/fallback.conf" \
    "${profile_dir}/syslinux/archiso_sys-linux.cfg" \
    "${profile_dir}/airootfs/usr/local/bin/aetheros-installer" \
    "${profile_dir}/airootfs/usr/local/bin/aetheros-first-login" \
    "${profile_dir}/airootfs/etc/systemd/system/drm-module-load.target.d/10-aetheros-timeout.conf" \
    "${profile_dir}/airootfs/etc/systemd/system/aetheros-branding.service" \
    "${profile_dir}/airootfs/usr/share/aetheros/lsb-release" \
    "${profile_dir}/airootfs/usr/share/backgrounds/aetheros-wallpaper.svg" \
    "${profile_dir}/airootfs/etc/os-release" \
    "${profile_dir}/airootfs/etc/issue" \
    "${profile_dir}/airootfs/etc/skel/.config/kdeglobals" \
    "${profile_dir}/airootfs/etc/skel/Desktop/Install AetherOS.desktop" \
    "${profile_dir}/airootfs/etc/sddm.conf.d/10-aetheros.conf"; do
    test -s "${required}"
done

for package in steam gamemode lib32-gamemode gamescope mangohud sddm \
    vulkan-intel vulkan-radeon lib32-mesa; do
    grep -Fxq "${package}" "${extras_file}" || {
        printf 'Missing required package: %s\n' "${package}" >&2
        exit 1
    }
done

grub_modes="$(BOOTLOADER=grub bash -c \
    'declare -A file_permissions; source "$1"; echo "${bootmodes[*]}"' \
    _ "${profile_dir}/profiledef.sh")"
systemd_boot_modes="$(BOOTLOADER=systemd-boot bash -c \
    'declare -A file_permissions; source "$1"; echo "${bootmodes[*]}"' \
    _ "${profile_dir}/profiledef.sh")"
test "${grub_modes}" = "bios.syslinux uefi.grub"
test "${systemd_boot_modes}" = "bios.syslinux uefi.systemd-boot"
if BOOTLOADER=invalid bash -c \
    'declare -A file_permissions; source "$1"' _ "${profile_dir}/profiledef.sh" 2>/dev/null; then
    echo "Unsupported BOOTLOADER should fail profile loading." >&2
    exit 1
fi
grep -q '^\[multilib\]$' "${profile_dir}/pacman.conf"
grep -q '^\[multilib\]$' "${profile_dir}/airootfs/etc/pacman.conf"
grep -q '^ID=aetheros$' "${profile_dir}/airootfs/etc/os-release"
grep -q '^aetheros-live$' "${profile_dir}/airootfs/etc/hostname"
grep -q '^AccentColor=0,229,255$' "${profile_dir}/airootfs/etc/skel/.config/kdeglobals"
grep -q '^DISTRIB_ID=AetherOS$' \
    "${profile_dir}/airootfs/usr/share/aetheros/lsb-release"
grep -q '^Before=display-manager.service$' \
    "${profile_dir}/airootfs/etc/systemd/system/aetheros-branding.service"
test -L "${profile_dir}/airootfs/etc/systemd/system/multi-user.target.wants/aetheros-branding.service"
test -L "${profile_dir}/airootfs/etc/systemd/system/multi-user.target.wants/NetworkManager.service"
test -L "${profile_dir}/airootfs/etc/systemd/system/bluetooth.target.wants/bluetooth.service"
test -L "${profile_dir}/airootfs/etc/systemd/system/multi-user.target.wants/power-profiles-daemon.service"
test -L "${profile_dir}/airootfs/etc/systemd/system/multi-user.target.wants/qemu-guest-agent.service"
test -L "${profile_dir}/airootfs/etc/systemd/system/sockets.target.wants/spice-vdagentd.socket"
test ! -L "${profile_dir}/airootfs/etc/systemd/system/multi-user.target.wants/sshd.service"
grep -q '^PasswordAuthentication no$' \
    "${profile_dir}/airootfs/etc/ssh/sshd_config.d/10-archiso.conf"
grep -q '^PermitEmptyPasswords no$' \
    "${profile_dir}/airootfs/etc/ssh/sshd_config.d/10-archiso.conf"
grep -q '^PermitRootLogin no$' \
    "${profile_dir}/airootfs/etc/ssh/sshd_config.d/10-archiso.conf"

for package in hyperv open-vm-tools qemu-guest-agent spice-vdagent \
    virtualbox-guest-utils vulkan-virtio cachyos-drm-awaiter; do
    grep -Fxq "${package}" "${packages_file}" || {
        printf 'Missing required package: %s\n' "${package}" >&2
        exit 1
    }
done

if grep -Eq '^[[:space:]]*SigLevel[[:space:]]*=.*TrustAll' \
    "${profile_dir}/pacman.conf" \
    "${profile_dir}/airootfs/etc/pacman.conf" \
    "${profile_dir}/airootfs/etc/pacman-more.conf"; then
    echo "Pacman must not trust unsigned or untrusted repository packages." >&2
    exit 1
fi

grep -q '^JobTimeoutSec=180s$' \
    "${profile_dir}/airootfs/etc/systemd/system/drm-module-load.target.d/10-aetheros-timeout.conf"
grep -q 'nomodeset' "${profile_dir}/efiboot/loader/entries/fallback.conf"
grep -q 'nomodeset' "${profile_dir}/syslinux/archiso_sys-linux.cfg"
grep -q 'nomodeset' "${profile_dir}/grub/grub.cfg"

for helper in buildiso.sh util.sh util-*.sh scripts/*.sh \
    "${profile_dir}/airootfs/root/.automated_script.sh" \
    "${profile_dir}"/airootfs/usr/local/bin/*; do
    test -x "${helper}" || {
        printf 'Helper script is not executable: %s\n' "${helper}" >&2
        exit 1
    }
done

combined_packages="$(mktemp)"
trap 'rm -f "${combined_packages}"' EXIT
cat "${packages_file}" "${extras_file}" \
    | sed '/^[[:space:]]*#/d; /^[[:space:]]*$/d' \
    | sort > "${combined_packages}"
if uniq -d "${combined_packages}" | grep -q .; then
    echo "Duplicate package names found in the profile." >&2
    uniq -d "${combined_packages}" >&2
    exit 1
fi

echo "Profile checks passed."
