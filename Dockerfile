FROM archlinux:latest

RUN pacman -Syu --noconfirm --needed \
    archiso \
    base-devel \
    git \
    grub \
    imagemagick \
    librsvg \
    libwebp \
    mkinitcpio-archiso \
    sudo \
    squashfs-tools \
    && pacman-key --init \
    && pacman-key --keyserver hkps://keyserver.ubuntu.com \
        --recv-keys 882DCFE48E2051D48E2562ABF3B607488DB35A47 \
    && fingerprint="$(gpg --homedir /etc/pacman.d/gnupg --with-colons \
        --fingerprint 882DCFE48E2051D48E2562ABF3B607488DB35A47 \
        | awk -F: '$1 == "fpr" { print $10; exit }')" \
    && test "$fingerprint" = "882DCFE48E2051D48E2562ABF3B607488DB35A47" \
    && pacman-key --lsign-key 882DCFE48E2051D48E2562ABF3B607488DB35A47 \
    && pacman -Scc --noconfirm

WORKDIR /src
