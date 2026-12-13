#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
source "$DOTFILES_DIR/scripts/lib.sh"
shared_setup "$DOTFILES_DIR"

# System preferences and Dock
if ask "Apply macOS defaults now?"; then
    bash "$DOTFILES_DIR/macos/defaults.sh"
fi

# Switch to modern Homebrew bash
brew_bash="$(brew --prefix)/bin/bash"

if ! grep -Fqx "$brew_bash" /etc/shells; then
    echo "$brew_bash" | sudo tee -a /etc/shells >/dev/null
fi

if [[ "$SHELL" != "$brew_bash" ]]; then
    chsh -s "$brew_bash"
fi

: '
To use Touch ID for sudo:
sudo cp /etc/pam.d/sudo_local.template /etc/pam.d/sudo_local
sudo nano /etc/pam.d/sudo_local

Uncomment:
auth sufficient pam_tid.so

I would `sed` this but I am scared it would be off by one character or something and obliterate my sudo (did this once by accident and had to wipe my MacBook because of it)
'
