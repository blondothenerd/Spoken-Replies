#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
swift build -c release
BIN="$(swift build -c release --show-bin-path)"
APP="$PWD/dist/Spoken Replies.app"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN/KokoroReplies" "$APP/Contents/MacOS/KokoroReplies"
cp "$BIN/libMisakiSwift.dylib" "$APP/Contents/MacOS/"
for bundle in "$BIN"/*.bundle; do
    ditto "$bundle" "$APP/Contents/Resources/$(basename "$bundle")"
done
cp Assets/Info.plist "$APP/Contents/Info.plist"
cp Assets/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
codesign --force --deep --sign - "$APP"
echo "Built: $APP"
