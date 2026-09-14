#!/usr/bin/env bash
set -euo pipefail

# NSGlobalDomain
defaults write NSGlobalDomain NSAutomaticWindowAnimationsEnabled -bool false
defaults write NSGlobalDomain "com.apple.keyboard.fnState" -bool true
defaults write NSGlobalDomain "com.apple.mouse.tapBehavior" -int 1
defaults write NSGlobalDomain AppleTemperatureUnit -string "Celsius"
defaults write NSGlobalDomain AppleInterfaceStyle -string "Dark"
defaults write NSGlobalDomain AppleICUForce24HourTime -bool true
defaults write NSGlobalDomain KeyRepeat -int 2

# Trackpad
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad TrackpadRightClick -bool true
defaults write com.apple.AppleMultitouchTrackpad Clicking -bool true
defaults write com.apple.AppleMultitouchTrackpad TrackpadRightClick -bool true

# Dock
defaults write com.apple.dock autohide -bool true

# Finder
defaults write com.apple.finder AppleShowAllFiles -bool true
defaults write com.apple.finder CreateDesktop -bool false
defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false
defaults write com.apple.finder FXRemoveOldTrashItems -bool true
defaults write com.apple.finder QuitMenuItem -bool true

# WindowManager
defaults write com.apple.WindowManager StandardHideWidgets -bool true
defaults write com.apple.WindowManager StandardHideDesktopIcons -bool true

# Caps Lock → Escape (via hidutil — resets on reboot; run on login via LaunchAgent or set in System Settings > Keyboard > Modifier Keys)
hidutil property --set '{"UserKeyMapping":[{"HIDKeyboardModifierMappingSrc":0x700000039,"HIDKeyboardModifierMappingDst":0x70000002B}]}' &>/dev/null || true

# Restart affected apps
for app in "Dock" "Finder"; do
  killall "${app}" &>/dev/null || true
done

echo "macOS defaults applied."
