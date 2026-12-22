#!/usr/bin/env bash
# Builds the app for the simulator, then opens each main screen in each language
# and saves a screenshot, so the app can be checked without a Mac.
# Usage: scripts/simulator-screenshots.sh <simulator-udid> <output-dir>
set -euo pipefail

SIM_ID="$1"
OUT_DIR="$2"
BUNDLE_ID="com.wdr.globalmathclub"
DERIVED="${RUNNER_TEMP:-/tmp}/gmc-derived"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

mkdir -p "$OUT_DIR"

xcodebuild build \
  -project "$ROOT/App/GlobalMathClub.xcodeproj" \
  -scheme GlobalMathClub \
  -configuration Debug \
  -destination "id=$SIM_ID" \
  -derivedDataPath "$DERIVED" \
  CODE_SIGNING_ALLOWED=NO -quiet

APP="$DERIVED/Build/Products/Debug-iphonesimulator/GlobalMathClub.app"

xcrun simctl boot "$SIM_ID" 2>/dev/null || true
xcrun simctl bootstatus "$SIM_ID" -b
xcrun simctl status_bar "$SIM_ID" override --time "9:41" --batteryState charged --batteryLevel 100 || true
xcrun simctl install "$SIM_ID" "$APP"

# language:locale pairs
LANGUAGES="en:en_US pt-BR:pt_BR pt-PT:pt_PT es-MX:es_MX es:es_ES fr:fr_FR fr-CA:fr_CA"
TABS="0:methods 1:fractions 2:relays 3:teacher"

for pair in $LANGUAGES; do
  lang="${pair%%:*}"
  locale="${pair##*:}"
  for tab in $TABS; do
    index="${tab%%:*}"
    name="${tab##*:}"
    xcrun simctl terminate "$SIM_ID" "$BUNDLE_ID" 2>/dev/null || true
    # Let the close animation finish, or the next screenshot can catch a black launch frame.
    sleep 2
    xcrun simctl launch "$SIM_ID" "$BUNDLE_ID" \
      -AppleLanguages "($lang)" -AppleLocale "$locale" \
      -gmcStartTab "$index" -gmcUnlockGrownUps YES >/dev/null
    sleep 6
    xcrun simctl io "$SIM_ID" screenshot "$OUT_DIR/${lang}_${index}_${name}.png" >/dev/null
    echo "Saved ${lang}_${index}_${name}.png"
  done
done

# The Pro screen, for the App Review screenshot of each in-app purchase.
xcrun simctl terminate "$SIM_ID" "$BUNDLE_ID" 2>/dev/null || true
sleep 2
xcrun simctl launch "$SIM_ID" "$BUNDLE_ID" \
  -AppleLanguages "(en)" -AppleLocale en_US \
  -gmcStartTab 4 -gmcUnlockGrownUps YES -gmcOpenPaywall YES -gmcSampleProducts YES >/dev/null
sleep 8
xcrun simctl io "$SIM_ID" screenshot "$OUT_DIR/review_paywall.png" >/dev/null
echo "Saved review_paywall.png"
