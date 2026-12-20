#!/bin/zsh
# Copy a complete skill into one selected host, without replacing an existing skill.
set -eu
cd -- "${0:A:h}"
source_dir="$PWD/mac-storage-review"
app="$source_dir/DiskLens.app"
[[ -f "$source_dir/SKILL.md" && -x "$app/Contents/MacOS/DiskLens" ]] || { print -u2 "请先完整解压 Skill 安装包。"; exit 1; }
/usr/bin/codesign --verify --strict --all-architectures "$app"
choice=${1:-}
if (( $# > 1 )) && ! { (( $# == 2 )) && [[ "$choice" == 9 || "$choice" == workbuddy ]]; }; then
    print -u2 '只可选择一个安装位置。仅 WorkBuddy 接受第二个参数（项目的绝对路径）。'
    exit 2
fi
if [[ -z "$choice" ]]; then
    print 'DiskLens  ·  选择要使用的本机助手'
    print '  1  Codex                5  千问办公'
    print '  2  Claude Code          6  Qoder'
    print '  3  Gemini CLI           7  CodeBuddy Code'
    print '  4  ~/.agents/skills     8  Qwen Code'
    print '  9  WorkBuddy 项目       0  取消'
    print '扣子桌面端可直接从「本机技能扫描」添加解压后的 mac-storage-review 文件夹。'
    read -r 'choice?请输入序号并回车：' || exit 0
fi
case "$choice" in
    1|codex)       folder="${CODEX_HOME:-$HOME/.codex}/skills" ;;
    2|claude)      folder="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills" ;;
    3|gemini)      folder="$HOME/.gemini/skills" ;;
    4|agents)      folder="$HOME/.agents/skills" ;;
    5|qwenwork)    folder="$HOME/.qwenworkcn/skills" ;;
    6|qoder)       folder="$HOME/.qoder/skills" ;;
    7|codebuddy)   folder="$HOME/.codebuddy/skills" ;;
    8|qwen)        folder="$HOME/.qwen/skills" ;;
    9|workbuddy)
        project=${2:-}
        if [[ -z "$project" ]]; then
            print '只安装到所选 WorkBuddy 项目的 .codebuddy/skills 目录。请勿将本机应用提交到共享仓库。'
            print '在访达选中项目文件夹，按 ⌥⌘C 复制路径，然后粘贴到这里。'
            IFS= read -r 'project?项目绝对路径（直接回车取消）：' || exit 0
        fi
        [[ -n "$project" ]] || exit 0
        [[ "$project" == /* && -d "$project" && "${project:A}" != / ]] || { print -u2 '请选择已存在的项目文件夹。'; exit 2; }
        folder="${project:A}/.codebuddy/skills"
        [[ ! -L "${folder:h}" && ! -L "$folder" ]] || { print -u2 '项目技能目录指向其他位置，请核对后手动安装。'; exit 2; }
        ;;
    0|'') exit 0 ;;
    *) print -u2 '请输入 0 到 9 的序号。未写入任何文件。'; exit 2 ;;
esac
[[ "$folder" == /* ]] || { print -u2 '安装位置必须是绝对路径。'; exit 2; }
dest="$folder/mac-storage-review"
if [[ -e "$dest" || -L "$dest" ]]; then
    print -u2 -- "已存在 $dest，未覆盖。请先将原版移到技能目录外备份。"
    exit 1
fi
# Stage and verify a complete copy before making it discoverable.
if [[ "${dest:A}/" == "${source_dir:A}/"* ]]; then
    print -u2 '安装位置不能在安装包的技能文件夹内。'; exit 2
fi
/bin/mkdir -p -- "$folder"
stage=$(/usr/bin/mktemp -d "$folder/.disklens.XXXXXXXX")
trap '/bin/rm -rf -- "$stage"' EXIT
/usr/bin/ditto "$source_dir" "$stage/mac-storage-review"
/usr/bin/codesign --verify --strict --all-architectures "$stage/mac-storage-review/DiskLens.app"
/bin/chmod 700 "$stage/mac-storage-review"
/bin/mv -n "$stage/mac-storage-review" "$folder/"
[[ ! -e "$stage/mac-storage-review" ]] || { print -u2 '安装位置已被占用，未覆盖。'; exit 1; }
print -- "已安装到 $dest"
print '在助手中新开本机会话，输入「用 mac-storage-review 打开 DiskLens」。'
print '首次启动若被拦截，先核对来源和校验值。仅在信任时，到「系统设置 → 隐私与安全性 → 安全性」找到 DiskLens 旁的「仍要打开」。'
