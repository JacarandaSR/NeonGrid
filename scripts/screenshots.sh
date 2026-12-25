#!/bin/bash
# Captures App Store screenshots (iPhone 6.9", 1320x2868) in French and English.
# Uses the Debug-only screenshot mode (-NGScreenshot <scene>): no ads, frozen boards, sample scores.
# Output: AppStoreScreenshots/<lang>/NN-<scene>.png
set -euo pipefail
cd "$(dirname "$0")/.."
export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"

DEVICE_NAME="NeonGrid Screenshots"
DEVICE_TYPE="com.apple.CoreSimulator.SimDeviceType.iPhone-17-Pro-Max"
BUNDLE_ID="com.neongrid.game"
OUT="AppStoreScreenshots"
DERIVED="${TMPDIR:-/tmp}/neongrid-screenshots-dd"
SCENES=(menu game4 game6 game10 levelComplete highScores)
LANGS=(fr en)

# Dedicated simulator, created once on the newest installed iOS runtime.
UDID=$(xcrun simctl list devices available | grep "$DEVICE_NAME (" | grep -oE '[0-9A-F-]{36}' | head -1 || true)
if [ -z "$UDID" ]; then
  RUNTIME=$(xcrun simctl list runtimes available | grep -oE 'com\.apple\.CoreSimulator\.SimRuntime\.iOS-[0-9-]+' | sort -V | tail -1)
  UDID=$(xcrun simctl create "$DEVICE_NAME" "$DEVICE_TYPE" "$RUNTIME")
fi
xcrun simctl boot "$UDID" 2>/dev/null || true
xcrun simctl bootstatus "$UDID" -b >/dev/null

echo "Building (Debug, simulator)…"
xcodebuild -workspace NeonGrid.xcworkspace -scheme NeonGrid -configuration Debug \
  -destination "id=$UDID" -derivedDataPath "$DERIVED" -quiet build
xcrun simctl install "$UDID" "$DERIVED/Build/Products/Debug-iphonesimulator/NeonGrid.app"

xcrun simctl status_bar "$UDID" override --time 9:41 --dataNetwork wifi --wifiMode active --wifiBars 3 \
  --cellularMode active --cellularBars 4 --batteryState charged --batteryLevel 100

for lang in "${LANGS[@]}"; do
  mkdir -p "$OUT/$lang"
  index=1
  for scene in "${SCENES[@]}"; do
    xcrun simctl terminate "$UDID" "$BUNDLE_ID" 2>/dev/null || true
    xcrun simctl launch "$UDID" "$BUNDLE_ID" -NGScreenshot "$scene" -Language "$lang" -AppleLanguages "($lang)" >/dev/null
    sleep 4 # launch + full-screen cover / sheet animation
    file="$OUT/$lang/$(printf %02d "$index")-$scene.png"
    xcrun simctl io "$UDID" screenshot "$file" >/dev/null
    echo "  $file"
    index=$((index + 1))
  done
done

xcrun simctl terminate "$UDID" "$BUNDLE_ID" 2>/dev/null || true
xcrun simctl status_bar "$UDID" clear
echo "Done."
