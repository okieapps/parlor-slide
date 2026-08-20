#!/bin/bash
cd ~/Desktop/OkieApps/parlor_slide
export PATH="$PATH:/Users/benwinter/Documents/share/flutter/bin:/opt/homebrew/bin"

# Pre-build: ensure native_assets directory exists and is clean
mkdir -p build/native_assets/ios
xattr -cr build/ 2>/dev/null || true

# Run Flutter build
flutter build ipa --release
