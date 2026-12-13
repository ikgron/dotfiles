#!/usr/bin/env bash
set -euo pipefail

COMPUTER_NAME="ThinkPad"
DOCK_APPS=(
    "/System/Applications/Apps.app"
    "/System/Applications/System Settings.app"
    "/System/Volumes/Preboot/Cryptexes/App/System/Applications/Safari.app"
    "/Applications/LibreWolf.app"
    "/System/Applications/Music.app"
    "/Applications/Zed.app"
    "/Applications/VSCodium.app"
    "/Applications/Ghostty.app"
    "/Applications/Bitwarden.app"
)

osascript -e 'tell application "System Settings" to quit'

# Computer name
for name_type in ComputerName HostName LocalHostName; do
    sudo scutil --set "$name_type" "$COMPUTER_NAME"
done
sudo defaults write /Library/Preferences/SystemConfiguration/com.apple.smb.server NetBIOSName -string "$COMPUTER_NAME"

# Finder
defaults write com.apple.finder QuitMenuItem -bool true # ⌘Q also hides desktop icons
defaults write com.apple.finder AppleShowAllFiles -bool true
defaults write com.apple.finder _FXShowPosixPathInTitle -bool true
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true

# TextEdit (needs Full Disk Access for the terminal)
defaults write com.apple.TextEdit RichText -int 0

# Keyboard
defaults write NSGlobalDomain KeyRepeat -int 3
defaults write NSGlobalDomain InitialKeyRepeat -int 12
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false

# Dock
if command -v dockutil &>/dev/null; then
    dockutil --no-restart --remove all
    for app in "${DOCK_APPS[@]}"; do
        dockutil --no-restart --add "$app"
    done
else
    echo "Warning: dockutil not installed, skipping Dock." >&2
fi

killall Dock Finder SystemUIServer &>/dev/null || true
