#!/usr/bin/env bash
set -euo pipefail

# Get location of this repo
DOTFILES_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

source "$DOTFILES_DIR/scripts/lib.sh"
shared_setup "$DOTFILES_DIR"

# Set variables
UDEV_CONFIG_DEST="/etc/udev/hwdb.d/99-keyboard.hwdb"
BASH_PATH="$(command -v bash)"
CURRENT_SHELL="$(getent passwd "$USER" | cut -d: -f7)"

# Symlink files in linux/config/* to ~/.config
CONFIG_SRC="$DOTFILES_DIR/linux/config"
CONFIG_DEST="${XDG_CONFIG_HOME:-$HOME/.config}"

while IFS= read -r -d '' src; do
    rel="${src#"$CONFIG_SRC"/}"
    dest="$CONFIG_DEST/$rel"

    mkdir -p -- "$(dirname -- "$dest")"
    ln -sfv -- "$src" "$dest"
done < <(find "$CONFIG_SRC" -type f -print0)

# Restart wireplumber
systemctl --user try-restart wireplumber.service || true

# Symlink udev hwdb rules
sudo mkdir -p -- "$(dirname "$UDEV_CONFIG_DEST")"
sudo ln -sfv \
    "$DOTFILES_DIR/linux/system/udev/hwdb.d/99-keyboard.hwdb" \
    "$UDEV_CONFIG_DEST"

# Reload udev hwdb
sudo systemd-hwdb update
sudo udevadm control --reload-rules
sudo udevadm trigger --subsystem-match=input

# Change shell to bash (CachyOS defaults to fish)
if [[ "$(realpath "$CURRENT_SHELL")" != "$(realpath "$BASH_PATH")" ]]; then
    chsh -s "$BASH_PATH"
    read -rp "Reboot now? (y/n): " confirm
    if [[ "$confirm" =~ ^[Yy]$ ]]; then
        sudo reboot
    fi
fi
