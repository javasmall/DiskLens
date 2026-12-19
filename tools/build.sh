#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p .build
work=$(mktemp -d "$PWD/.build/build.XXXXXXXX")
trap 'rm -rf "$work"' EXIT
app="$work/DiskLens.app"
mac="$app/Contents/MacOS"
res="$app/Contents/Resources"
mkdir -p "$mac" "$res/Web" "$work/DiskLens.iconset"
cp tools/Info.plist "$app/Contents/"
cp Web/{app.js,index.html,style.css,demo.mp4} "$res/Web/"
xcrun swift tools/Icon.swift "$work/DiskLens.iconset"
iconutil -c icns "$work/DiskLens.iconset" -o "$res/DiskLens.icns"
for cpu in arm64 x86_64; do
    xcrun swiftc -swift-version 5 -target "$cpu-apple-macos12" -O -whole-module-optimization -module-name DiskLens Sources/*.swift -o "$work/$cpu"
done
xcrun lipo -create "$work/arm64" "$work/x86_64" -output "$mac/DiskLens"
xcrun lipo "$mac/DiskLens" -verify_arch arm64 x86_64
if [[ -n "${SIGN_IDENTITY:-}" ]]; then
    codesign -f --timestamp --options runtime -s "$SIGN_IDENTITY" "$app"
else
    codesign -f -s - "$app"
fi
codesign --verify --strict --all-architectures "$app"
dest=mac-storage-review/DiskLens.app
if [[ -e "$dest" ]]; then mv "$dest" "$work/previous.app"; fi
mv "$app" "$dest"
"$dest/Contents/MacOS/DiskLens" --version
