#!/usr/bin/env bash
# macOS preferences. Safe to re-run.
set -euo pipefail

# Dock: auto-hide, appear instantly, no slide animation
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock autohide-delay -float 0
defaults write com.apple.dock autohide-time-modifier -float 0

killall Dock
echo "macOS settings applied."
