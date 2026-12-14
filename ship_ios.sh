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

# 3) build + upload in one step (destination=upload in ExportOptions.plist).
#    With destination=upload, flutter build ipa uploads successfully and then
#    throws a harmless "Flutter failed to list directory ... build/ios/ipa"
#    because it looks for a local .ipa that an upload never writes. The upload
#    is already done by then, so we swallow that one specific message and fail
#    loudly on anything else.
set +e
flutter build ipa --release --export-options-plist=ios/ExportOptions.plist 2>&1 | tee /tmp/ps_ship_build.log
CODE=${pipestatus[1]}
set -e
if [ $CODE -ne 0 ]; then
  if grep -q "failed to list directory" /tmp/ps_ship_build.log; then
    echo "(Ignored Flutter's post-upload listing quirk — the upload already went out.)"
  else
    echo "Build failed — see the output above."
    exit $CODE
  fi
fi

echo "Done. $NEW uploaded to App Store Connect — appears in TestFlight after ~10-15 min."
