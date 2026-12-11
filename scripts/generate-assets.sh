#!/usr/bin/env bash
set -euo pipefail
umask 022

command -v rsvg-convert >/dev/null || {
    echo "Missing rsvg-convert; install librsvg to generate the ISO artwork." >&2
    exit 1
}

test -s AetherOS.png || {
    echo "Missing the AetherOS logo source file AetherOS.png." >&2
    exit 1
}

if command -v magick >/dev/null; then
    image_tool=(magick)
elif command -v convert >/dev/null; then
    image_tool=(convert)
else
    echo "Missing ImageMagick; install it to generate the ISO artwork." >&2
    exit 1
fi

temp_dir="$(mktemp -d)"
trap 'rm -rf "${temp_dir}"' EXIT

wallpaper="archiso/airootfs/usr/share/backgrounds/aetheros-wallpaper.png"
logo="archiso/airootfs/usr/share/pixmaps/aetheros-logo.png"
mkdir -p "$(dirname "${wallpaper}")"
mkdir -p "$(dirname "${logo}")"
rsvg-convert --width 1920 --height 1080 \
    --output "${temp_dir}/background.png" \
    archiso/airootfs/usr/share/backgrounds/aetheros-wallpaper.svg

"${image_tool[@]}" AetherOS.png -fuzz 8% -transparent '#070d1d' \
    -trim +repage -resize 800x800 \
    "${temp_dir}/logo.png"
"${image_tool[@]}" "${temp_dir}/background.png" "${temp_dir}/logo.png" \
    -gravity center -composite "${wallpaper}"
"${image_tool[@]}" AetherOS.png -fuzz 8% -transparent '#070d1d' \
    -trim +repage -resize 512x512 "${logo}"
chmod 755 "$(dirname "${wallpaper}")" "$(dirname "${logo}")"
chmod 644 "${wallpaper}" "${logo}"

for splash in \
    archiso/grub/splash.png \
    archiso/syslinux/splash.png \
    archiso/syslinux/splash1.png; do
    "${image_tool[@]}" "${wallpaper}" \
        -resize '1024x768^' -gravity center -extent 1024x768 \
        -depth 8 "PNG24:${splash}"
    chmod 644 "${splash}"
done
