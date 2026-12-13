#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
source "$DOTFILES_DIR/scripts/lib.sh"
shared_setup "$DOTFILES_DIR"

# Config files
link_files "$DOTFILES_DIR/linux/config" "${XDG_CONFIG_HOME:-$HOME/.config}"
systemctl --user try-restart wireplumber.service || true

# Keyboard remap
hwdb_src="$DOTFILES_DIR/linux/system/udev/hwdb.d/99-keyboard.hwdb"
hwdb_dest="/etc/udev/hwdb.d/99-keyboard.hwdb"

sudo mkdir -p -- "$(dirname -- "$hwdb_dest")"
sudo ln -sfv -- "$hwdb_src" "$hwdb_dest"
sudo systemd-hwdb update
sudo udevadm control --reload-rules
sudo udevadm trigger --subsystem-match=input

# Login shell (CachyOS defaults to fish)
bash_path="$(command -v bash)"
login_shell="$(getent passwd "$USER" | cut -d: -f7)"

if [[ "$(realpath "$login_shell")" != "$(realpath "$bash_path")" ]]; then
    chsh -s "$bash_path"
    if ask "Reboot now?"; then
        sudo reboot
    fi
fi
