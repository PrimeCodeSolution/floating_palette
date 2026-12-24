#!/bin/bash
# resign.sh — Re-sign the app with a team-cert-based designated requirement.
#
# Flutter signs with CDHash (changes every build, breaking TCC grants).
# This re-signs with a stable DR: identifier + anchor apple generic + cert OU = TEAMID.
# TCC stores this DR once; all future rebuilds with the same Apple Development cert
# satisfy it automatically — CDHash changes are irrelevant.
#
# One-time setup:
#   1. make build && make resign
#   2. System Settings → Accessibility → add the app
#   Done. Never re-add. Use 'make dev' for hot reload going forward.

set -euo pipefail

APP="${1:-build/macos/Build/Products/Debug/example.app}"

if [ ! -d "$APP" ]; then
  echo "Error: '$APP' not found. Run 'flutter build macos --debug' first."
  exit 1
fi

BUNDLE_ID=$(/usr/libexec/PlistBuddy -c "Print CFBundleIdentifier" "$APP/Contents/Info.plist")

# Auto-detect signing identity and extract TEAMID from the parenthetical
IDENTITY=$(security find-identity -v -p codesigning | grep "Apple Development" | head -1 | sed 's/.*"\(.*\)"/\1/')
if [ -z "$IDENTITY" ]; then
  echo "Error: No 'Apple Development' identity found. Check your certificates in Keychain."
  exit 1
fi
TEAMID=$(echo "$IDENTITY" | sed 's/.*(\([^)]*\))/\1/')

DR="identifier \"$BUNDLE_ID\" and anchor apple generic and certificate leaf[subject.OU] = \"$TEAMID\""

echo "App:         $APP"
echo "Bundle ID:   $BUNDLE_ID"
echo "Identity:    $IDENTITY"
echo "Team ID:     $TEAMID"
echo "Requirement: $DR"
echo ""

codesign --force --deep \
  --sign "$IDENTITY" \
  --requirements "=designated => $DR" \
  "$APP"

echo "Re-signed. Designated requirement is now team-cert-based (stable across rebuilds)."
echo ""
echo "Verify: codesign -d -r- \"$APP\""
echo ""
echo "First time? Add the app to System Settings → Accessibility, then you're done."
echo "Future Dart changes: use 'make dev' (open + flutter attach, no rebuild needed)."
