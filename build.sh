#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
swift build -c release --product ElephantCopy
BIN="$(swift build -c release --product ElephantCopy --show-bin-path)/ElephantCopy"
rm -rf ElephantCopy.app
mkdir -p ElephantCopy.app/Contents/MacOS ElephantCopy.app/Contents/Resources
cp "$BIN" ElephantCopy.app/Contents/MacOS/ElephantCopy
cp Resources/Info.plist ElephantCopy.app/Contents/Info.plist
cp Resources/AppIcon.icns ElephantCopy.app/Contents/Resources/
ID="ElephantCopy Local Signing"
security find-certificate -c "$ID" >/dev/null 2>&1 || ID=-
codesign --force --sign "$ID" ElephantCopy.app
echo "Hazır: $(pwd)/ElephantCopy.app"
