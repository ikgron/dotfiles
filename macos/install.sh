#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

if ! command -v brew &>/dev/null; then
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$(/opt/homebrew/bin/brew shellenv bash)"

brew analytics off
brew upgrade
brew bundle --file="$SCRIPT_DIR/Brewfile"
brew cleanup

if [[ -d /Applications/LibreWolf.app ]]; then
    xattr -dr com.apple.quarantine /Applications/LibreWolf.app
fi
