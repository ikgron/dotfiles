#!/usr/bin/env bash
set -euo pipefail

SOURCE="https://codeberg.org/parser/dotfiles"
TARBALL="$SOURCE/archive/refs/heads/main.tar.gz"
TARGET="$PWD/dotfiles"

echo "Downloading dotfiles to $TARGET..."

# Try curl first to skip xcode popup when running on a fresh macOS device
if command -v curl &>/dev/null; then
    mkdir -p "$TARGET"
    curl -f#L "$TARBALL" | tar -xzv -C "$TARGET" --strip-components=1 --exclude=".gitignore" --exclude="assets/*"
elif command -v git &>/dev/null; then
    git clone "$SOURCE" "$TARGET"
else
    echo "Error: needs curl or git." >&2
    exit 1
fi
