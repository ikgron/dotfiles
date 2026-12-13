#!/usr/bin/env bash
set -euo pipefail

# Update system
sudo pacman -Syu --noconfirm

# Install apps
sudo pacman -S --needed --noconfirm \
    btop \
    curl \
    eza \
    fastfetch \
    fontconfig \
    ghostty \
    git-delta \
    librewolf \
    mullvad-browser-bin \
    openrgb \
    prismlauncher \
    protonup-qt \
    proton-vpn-gtk-app \
    starship \
    steam \
    unzip \
    vesktop-bin \
    vscodium \
    zed \
    zoxide

# Fonts
FONTS=("FiraCode")
FONTS_DIR="$HOME/.local/share/fonts"
NERD_FONTS_URL="https://github.com/ryanoasis/nerd-fonts/releases/latest/download"

for font in "${FONTS[@]}"; do
    font_dir="$FONTS_DIR/$font"

    if compgen -G "$font_dir/*.[ot]tf" >/dev/null; then
        echo "$font already installed."
        continue
    fi

    zip="$(mktemp)"
    curl -fL "$NERD_FONTS_URL/$font.zip" -o "$zip"
    mkdir -p "$font_dir"
    unzip -qo "$zip" -d "$font_dir"
    rm -f "$zip"
    echo "$font installed."
done

fc-cache -f
