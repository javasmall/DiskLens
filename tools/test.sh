#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p .build
sources=()
for s in Sources/*.swift; do
    if [[ "$s" != Sources/main.swift ]]; then sources+=("$s"); fi
done
xcrun swiftc -swift-version 5 "${sources[@]}" tests/main.swift -o .build/tests
.build/tests
app=mac-storage-review/DiskLens.app
codesign --verify --strict --all-architectures "$app"
xcrun lipo "$app/Contents/MacOS/DiskLens" -verify_arch arm64 x86_64
diff -r Web "$app/Contents/Resources/Web"
"$app/Contents/MacOS/DiskLens" --capacity >/dev/null
