#!/usr/bin/env zsh
# Parlor Slide — one command: bump build, archive, upload to TestFlight.
# The upload happens INSIDE the export because ios/ExportOptions.plist sets
# destination=upload; it authenticates with the Apple ID signed into Xcode
# (team D79J8LWFF2). No Transporter, no altool, no API key needed.
set -e
export PATH="$PATH:/Users/benwinter/Documents/share/flutter/bin:/opt/homebrew/bin"
cd ~/OkieApps/parlor_slide

# 1) bump the build number (+1), keeping the marketing version
CUR=$(grep '^version:' pubspec.yaml | sed 's/version: //')
NAME=${CUR%%+*}; NUM=${CUR##*+}; NEW=$NAME+$((NUM+1))
sed -i '' "s/^version: .*/version: $NEW/" pubspec.yaml
echo "Version -> $NEW"

# 2) housekeeping this project needs before an iOS archive
mkdir -p build/native_assets/ios
xattr -cr build/ 2>/dev/null || true

# 3) build + upload in one step (destination=upload in ExportOptions.plist)
flutter build ipa --release --export-options-plist=ios/ExportOptions.plist

echo "Done. $NEW is uploading to App Store Connect — appears in TestFlight after ~10-15 min."
