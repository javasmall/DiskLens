#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p dist .build
stage=$(mktemp -d "$PWD/.build/release.XXXXXXXX")
trap 'rm -rf "$stage"' EXIT
app=mac-storage-review/DiskLens.app
codesign --verify --strict --all-architectures "$app"
mkdir -p "$stage/skill/mac-storage-review/agents"
cp README.md LICENSE '安装 Skill.command' "$stage/skill/"
cp mac-storage-review/{SKILL.md,磁盘盘点.command} "$stage/skill/mac-storage-review/"
cp mac-storage-review/agents/openai.yaml "$stage/skill/mac-storage-review/agents/"
ditto "$app" "$stage/skill/$app"
chmod +x "$stage/skill/安装 Skill.command" "$stage/skill/mac-storage-review/磁盘盘点.command"
if find "$stage/skill" \( -name .DS_Store -o -name '*.json' -o -name '*.log' -o -type l \) -print | grep -q .; then
    echo 'Unexpected file in release' >&2; exit 1
fi
mkdir -p "$stage/app"
cp README.md LICENSE "$stage/app/"
ditto "$app" "$stage/app/DiskLens.app"
for package in app skill; do
    mkdir -p "$stage/$package/docs"
    cp docs/first-open.svg docs/scan-modes.png "$stage/$package/docs/"
    cp demo.gif 首次打开.txt "$stage/$package/"
done
ditto -c -k --norsrc "$stage/app" "$stage/DiskLens-macOS.zip"
ditto -c -k --norsrc "$stage/skill" "$stage/mac-storage-review.zip"
# A single SKILL.md for hosts that reject native binaries. DiskLens runs from Applications.
mkdir -p "$stage/import/mac-storage-review"
cp mac-storage-review/SKILL.md "$stage/import/mac-storage-review/"
ditto -c -k --norsrc "$stage/import" "$stage/mac-storage-review-lite.zip"
xcrun swift tools/ZipNames.swift "$stage/DiskLens-macOS.zip" "$stage/mac-storage-review.zip"
for file in DiskLens-macOS.zip mac-storage-review.zip mac-storage-review-lite.zip; do
    unzip -tq "$stage/$file"
    mv "$stage/$file" dist/
done
cp Web/demo.mp4 dist/DiskLens-demo.mp4
(cd dist && shasum -a 256 DiskLens-macOS.zip mac-storage-review.zip mac-storage-review-lite.zip DiskLens-demo.mp4 > SHA256SUMS.txt)
