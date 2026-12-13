#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
EXTENSIONS=(
    albert.tabout
    EditorConfig.EditorConfig
    PKief.material-icon-theme
    usernamehw.errorlens
    zhuangtongfa.Material-theme
)

case "$(uname -s)" in
Darwin) settings_dir="$HOME/Library/Application Support/VSCodium/User" ;;
Linux) settings_dir="${XDG_CONFIG_HOME:-$HOME/.config}/VSCodium/User" ;;
*)
    echo "Error: unsupported OS." >&2
    exit 1
    ;;
esac

mkdir -p -- "$settings_dir"
ln -sfvn -- "$SCRIPT_DIR/settings.json" "$settings_dir/settings.json"

for ext in "${EXTENSIONS[@]}"; do
    codium --install-extension "$ext" --force
done
