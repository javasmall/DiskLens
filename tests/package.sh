#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p .build
version=$(plutil -extract CFBundleShortVersionString raw -o - tools/Info.plist)
p=$(mktemp -d "$PWD/.build/解压 测试.XXXXXX")
trap 'rm -rf "$p"' EXIT
from=${1:-dist}
(cd "$from" && shasum -a 256 -c SHA256SUMS.txt)
ditto -x -k "$from/DiskLens-macOS.zip" "$p/应用"
ditto -x -k "$from/mac-storage-review.zip" "$p/助手"
for path in "$p/应用" "$p/助手"; do
 cmp "$path/docs/first-open.svg" docs/first-open.svg
 cmp "$path/首次打开.txt" 首次打开.txt
 cmp "$path/README.md" README.md
done
export HOME="$p/测试 账户"
unset CODEX_HOME CLAUDE_CONFIG_DIR
install="$p/助手/安装 Skill.command"
mkdir -p "$HOME"
printf '0\n' | "$install" >/dev/null
test -z "$(ls -A "$HOME")"
if "$install" bad-selection 2>/dev/null; then exit 1; fi
test -z "$(ls -A "$HOME")"
n=0
for f in .codex .claude .gemini .agents; do
 n=$((n+1))
 printf '%s\n' "$n" | "$install" >"$p/message"
 dest="$HOME/$f/skills/mac-storage-review"
 test -s "$dest/SKILL.md"
 test -x "$dest/磁盘盘点.command"
 cmp "$dest/SKILL.md" mac-storage-review/SKILL.md
 codesign --verify --strict --all-architectures "$dest/DiskLens.app"
 xcrun lipo "$dest/DiskLens.app/Contents/MacOS/DiskLens" -verify_arch arm64 x86_64
 (cd "$dest" && ./DiskLens.app/Contents/MacOS/DiskLens --version | grep -Fx "DiskLens $version" && ./DiskLens.app/Contents/MacOS/DiskLens --capacity >/dev/null)
 echo "keep" > "$dest/sentinel"
 if printf '%s\n' "$n" | "$install" >/dev/null 2>&1; then exit 1; fi
 grep -q keep "$dest/sentinel"
 echo "$f installed + retained"
done
CODEX_HOME="$p/codex custom" "$install" codex >/dev/null
CLAUDE_CONFIG_DIR="$p/claude custom" "$install" claude >/dev/null
for f in 'codex custom' 'claude custom'; do test -s "$p/$f/skills/mac-storage-review/SKILL.md"; done
cmp "$p/应用/DiskLens.app/Contents/Resources/Web/app.js" Web/app.js
diff -r "$p/应用/DiskLens.app" "$p/助手/mac-storage-review/DiskLens.app"
echo 'PASS: archive contents, options, custom homes, cancel, invalid input, no overwrites'
