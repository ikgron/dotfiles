#!/usr/bin/env bash
set -euo pipefail

for tool in prettier shfmt; do
    if ! command -v "$tool" &>/dev/null; then
        echo "Missing dependency: $tool" >&2
        exit 1
    fi
done

cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."

prettier . --write --ignore-unknown

find . -path "./.git" -prune -o -type f \( \
    -name "*.sh" -o -name "*.bash" -o -name ".bash*" -o -name ".aliases" -o -name ".exports" \
    \) -exec shfmt -ln bash -i 4 -w {} +

echo "Formatted!"
