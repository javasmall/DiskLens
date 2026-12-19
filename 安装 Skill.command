#!/bin/zsh
# Install for the current user only. Leave existing installations untouched.
set -eu
cd -- "${0:A:h}"
source_dir="$PWD/mac-storage-review"
app="$source_dir/DiskLens.app"
dest="${CODEX_HOME:-$HOME/.codex}/skills/mac-storage-review"
if [[ -e "$dest" || -L "$dest" ]]; then
    print -u2 -- "已存在 $dest，未覆盖。请先将原版移到 skills 目录外备份。"
    exit 1
fi
[[ -f "$source_dir/SKILL.md" && -x "$app/Contents/MacOS/DiskLens" ]] || { print -u2 "请先完整解压下载包。"; exit 1; }
/usr/bin/codesign --verify --strict --all-architectures "$app"
/bin/mkdir -p -- "${dest:h}"
/bin/mkdir -m 700 -- "$dest"
/usr/bin/ditto "$source_dir" "$dest"
print -- "已安装到 $dest"
print -- '在 Codex 输入「用 $mac-storage-review 打开磁盘盘点」。'
