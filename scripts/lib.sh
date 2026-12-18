#!/usr/bin/env bash

# Returns success if the user answers Y/y
ask() {
    local answer
    read -rp "$1 (y/n): " answer
    [[ "$answer" =~ ^[Yy]$ ]]
}

# Symlink every file under $1 into $2, keeping the folder structure
link_files() {
    local src_root="$1"
    local dest_root="$2"
    local src dest

    while IFS= read -r -d '' src; do
        dest="$dest_root/${src#"$src_root"/}"
        mkdir -p -- "$(dirname -- "$dest")"
        ln -sfv -- "$src" "$dest"
    done < <(find "$src_root" -type f -print0)
}

setup_git() {
    local git_local="$1/config/git/config.local"
    local username email

    read -rp "Username: " username
    read -rp "Email: " email

    git config --file "$git_local" user.name "$username"
    git config --file "$git_local" user.email "$email"
    git config --file "$git_local" user.signingKey "$HOME/.ssh/id_ed25519.pub"
}

shared_setup() {
    local dotfiles_dir="$1"

    if command -v git &>/dev/null && ask "Set up Git now?"; then
        setup_git "$dotfiles_dir"
    fi

    link_files "$dotfiles_dir/config" "$HOME/.config"
    link_files "$dotfiles_dir/home" "$HOME"

    if command -v codium &>/dev/null && ask "Set up VSCodium settings and extensions now?"; then
        bash "$dotfiles_dir/vscodium/vscodium.sh"
    fi

    # https://github.com/Sothcheat/zed-code-runner
    if (command -v zed &>/dev/null || command -v zeditor &>/dev/null) && ask "Set up Zed code runner now?"; then
        curl -fsSL https://raw.githubusercontent.com/Sothcheat/zed-code-runner/main/install.sh | bash
    fi
}
