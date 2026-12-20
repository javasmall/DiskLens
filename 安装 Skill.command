#!/bin/zsh
# Install the complete skill into one explicitly selected local host.
set -eu
cd -- "${0:A:h}"
source_dir="$PWD/mac-storage-review"
app="$source_dir/DiskLens.app"
[[ -f "$source_dir/SKILL.md" && -x "$app/Contents/MacOS/DiskLens" ]] || { print -u2 "请先完整解压 Skill 安装包。"; exit 1; }
/usr/bin/codesign --verify --strict --all-architectures "$app"
if (( $# > 1 )); then print -u2 '只可选择一个安装位置。'; exit 2; fi
choice=${1:-}
if [[ -z "$choice" ]]; then
    print 'DiskLens  ·  选择一个 Skill 安装位置'
    print '  1    Codex'
    print '  2    Claude Code'
    print '  3    Gemini CLI'
    print '  4    通用目录 ~/.agents/skills（仅适用于读取此目录的助手）'
    print '  0    取消'
    print '其他助手可将整个 mac-storage-review 文件夹复制到其 skills 目录。'
    read -r 'choice?请输入序号并回车：' || exit 0
fi
case "$choice" in
    1|codex)       folder="${CODEX_HOME:-$HOME/.codex}/skills" ;;
    2|claude)      folder="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills" ;;
    3|gemini)      folder="$HOME/.gemini/skills" ;;
    4|agents)      folder="$HOME/.agents/skills" ;;
    0|'')          exit 0 ;;
    *)             print -u2 '请选择 1、2、3 或 4。未写入任何文件。'; exit 2 ;;
esac
[[ "$folder" == /* ]] || { print -u2 '安装位置必须是绝对路径。'; exit 2; }
dest="$folder/mac-storage-review"
if [[ -e "$dest" || -L "$dest" ]]; then
    print -u2 -- "已存在 $dest，未覆盖。请先将原版移到 skills 目录外备份。"
    exit 1
fi
/bin/mkdir -p -- "$folder"
/bin/mkdir -m 700 -- "$dest"
/usr/bin/ditto "$source_dir" "$dest"
print -- "已安装到 $dest"
print '在助手中输入「用 mac-storage-review 打开 DiskLens」。'
print '如果首次启动被拦截，先核对来源和校验值。仅在信任该版本时，前往「系统设置 → 隐私与安全性 → 安全性」，找到 DiskLens 旁的「仍要打开」。'
