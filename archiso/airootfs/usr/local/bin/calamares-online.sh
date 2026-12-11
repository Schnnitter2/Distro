#!/bin/bash
set -euo pipefail

main() {
    sudo timedatectl set-ntp true
    sudo pacman-key --init
    sudo pacman-key --populate archlinux cachyos
    sudo pacman -Sy --noconfirm archlinux-keyring cachyos-keyring
    sudo pacman-key --populate archlinux cachyos

    local progname="$(basename "$0")"
    local log="/home/liveuser/aetheros-install.log"
    local mode="online"  # TODO: keep this line for now

    local SYSTEM=""

    if [ -d /sys/firmware/efi ]; then
        SYSTEM="UEFI SYSTEM"
    else
        SYSTEM="BIOS/MBR SYSTEM"
    fi

    local ISO_VERSION="$(cat /etc/version-tag)"
    echo "USING ISO VERSION: ${ISO_VERSION}"

    # NOTE: in order to keep both releases working, we need to bump with -next postfix for both
    # calamares and installer libs
    sudo pacman -Sy --noconfirm cachyos-calamares cachyos-installer-libs

    # Get Hardware Informations
    inxi -F > "$log"

    cat <<EOF >> "$log"
########## $log by $progname
########## Started (UTC): $(date -u "+%x %X")
########## ISO version: $ISO_VERSION
########## System: $SYSTEM
EOF

    sudo cp "/usr/share/calamares/settings_${mode}.conf" /etc/calamares/settings.conf
    exec pkexec-wrapper calamares -D6 >> "$log" 2>&1
}

main "$@"
