# DiskLens · macOS 磁盘盘点

用本机网页找出 Mac 的空间都用在哪儿，逐层查看目录、复制路径，按风险挑选清理项。可独立运行，也可以让本机 AI 助手复核清单。**勾选、复制和导出都不会删除文件。**

**[下载 Mac 应用](https://github.com/javasmall/DiskLens/releases/latest/download/DiskLens-macOS.zip)** · **[下载通用 Skill](https://github.com/javasmall/DiskLens/releases/latest/download/mac-storage-review.zip)** · [校验文件](https://github.com/javasmall/DiskLens/releases/latest/download/SHA256SUMS.txt) · [所有版本](https://github.com/javasmall/DiskLens/releases)

适用于 macOS 12 或更高版本、APFS 启动盘，支持 Apple 芯片和 Intel。无需 Python、Node.js、Homebrew、Xcode 或管理员权限。应用内置网页和演示，盘点可离线完成。

> [!IMPORTANT]
> **首次打开被拦截？** 本版使用本地签名，尚未通过 Apple 公证。先点「完成」，[核对下载来源和校验值](#首次打开与校验)。确认信任后，前往 **系统设置 → 隐私与安全性 → 安全性**，在 DiskLens 右侧点 **「仍要打开」**。[查看位置示意](docs/first-open.svg)

## 20 秒操作演示

[![用示例数据演示查看空间分布、复制目录、勾选缓存和预览清单](demo.gif)](https://github.com/javasmall/DiskLens/releases/download/v1.0.1/DiskLens-demo.mp4)

[下载完整 MP4](https://github.com/javasmall/DiskLens/releases/download/v1.0.1/DiskLens-demo.mp4) · 也可在应用右上角点击「操作演示」。视频使用示例数据。

## 安装与使用

两种方式任选一种。Skill 已包含 Mac 应用。请在 [Releases](https://github.com/javasmall/DiskLens/releases/latest) 选择下方说明中的 ZIP。GitHub 自动生成的 Source code 只供开发者构建。

### 直接使用 Mac 应用

1. 下载 [DiskLens-macOS.zip](https://github.com/javasmall/DiskLens/releases/latest/download/DiskLens-macOS.zip)，用访达解压。
2. 双击 `DiskLens.app`，默认浏览器会打开本机网页并开始盘点。也可将应用拖到「应用程序」。
3. 在「空间分布」点击目录查看下一级。在「清理建议」核对项目和影响，勾选后从底栏预览、复制清理 Prompt 或导出 TXT。查看和导出不需要 AI 助手。

### 用本机 AI 助手启动

下载并解压 [通用 Skill 包](https://github.com/javasmall/DiskLens/releases/latest/download/mac-storage-review.zip)。只要助手能读取 `SKILL.md` 并在这台 Mac 上运行命令，就可以让它启动内置的 DiskLens。纯云端会话无法直接扫描你的 Mac。

1. 双击「安装 Skill.command」，选择一个安装位置。也可以将整个 `mac-storage-review` 文件夹手动复制到助手的技能目录。安装器不会覆盖已有版本，升级前请把旧文件夹移到技能目录外备份。
2. 按所用工具的方式刷新技能或开启新会话，输入 **“用 mac-storage-review 打开 DiskLens”**。只想看页面时，无需在对话里分析或清理。
3. 想继续分析时，可以说“列出优先清理项和每一项的影响”。确认需要清理后，再将导出的清单交给能访问本机的助手复核。个人文件、应用及副本需另行确认。

| 安装选项 | 默认的用户技能目录 |
| --- | --- |
| 1 · Codex | `~/.codex/skills/`，支持 `CODEX_HOME` |
| 2 · [Claude Code](https://code.claude.com/docs/en/skills) | `~/.claude/skills/`，支持 `CLAUDE_CONFIG_DIR` |
| 3 · [Gemini CLI](https://geminicli.com/docs/cli/skills/) | `~/.gemini/skills/` |
| 4 · 读取共享目录的助手 | `~/.agents/skills/` |

其他工具按各自文档选择目录。若只支持自定义命令，工作目录设为解压后的 `mac-storage-review`，启动命令为 `./DiskLens.app/Contents/MacOS/DiskLens --open`。使用这个命令无需安装到任何助手。

### 首次打开与校验

首次尝试打开后，如果 macOS 提示无法验证 DiskLens，先点「完成」。请确认 ZIP 来自本项目的 [Releases](https://github.com/javasmall/DiskLens/releases)，并用下方命令核对校验值。校验值可帮助判断下载文件是否一致，无法替代 Apple 的安全检查。

确认信任后，按 [Apple 官方指引](https://support.apple.com/zh-cn/102445) 打开「系统设置 → 隐私与安全性」，向下滚动到「安全性」。找到“已阻止 DiskLens 以保护 Mac”，点右侧「仍要打开」，再按提示确认。无需更改“允许以下来源的应用程序”。

![系统设置示意，在安全性区域内找到 DiskLens 右侧的仍要打开](docs/first-open.svg)

如果安装脚本被单独拦截，可手动复制 Skill 文件夹。若文件损坏、校验不一致或系统报告恶意软件，请停止运行。

把 [SHA256SUMS.txt](https://github.com/javasmall/DiskLens/releases/latest/download/SHA256SUMS.txt) 和同一版本的 ZIP 放在同一目录。在终端进入该目录并运行对应命令，输出应为文件名和 `OK`。

```sh
# Mac 应用
grep '  DiskLens-macOS.zip$' SHA256SUMS.txt | shasum -a 256 -c -

# 通用 Skill
grep '  mac-storage-review.zip$' SHA256SUMS.txt | shasum -a 256 -c -
```

## 如何读结果

- **空间分布**　点击目录名下钻，在导航栏复制当前目录。在大文件详情中可以分别复制文件路径和所在目录。汇总分组没有单一目录。
- **清理建议**　可再生成、按应用合计至少 20 MB 且扫描时未检测到相关进程的缓存优先显示。其他缓存、需确认的副本和应用内管理项分开列出。进程检测仅供参考。聊天媒体不参加批量选择。
- **大文件**　扫描常用个人目录和部分开发目录，列出分配空间至少 50 MB 的前 150 项。对下载目录顶层、同大小且已在本机的大型 DMG/PKG 计算内容摘要，每份最多 1 GB，每轮最多 2 GB。只提出多余副本，保留原件。
- **最近变化**　比较上次和本次仍可见的目录，优先显示变化至少 10 MB 的子目录。首次扫描建立基线。已消失的目录不会逐项回溯。
- **统计差额**　目录大小是分配块估算。APFS 共享数据块、系统保护及扫描期间的写入会影响统计。差额不能按容量直接回收。勾选项的大小也不保证等于实际释放量。

## 共享和许可

可免费使用、修改和再分发，保留 [MIT 许可声明](LICENSE)。如需从源码构建，请看[构建和发布](https://github.com/javasmall/DiskLens/blob/main/BUILD.md)。程序不要求注册或联网激活。是否使用 AI 助手由你决定。

## 隐私和排障

首次扫描时 macOS 可能询问是否允许访问桌面、文稿或下载目录。可拒绝，结果只涵盖可读取内容。全盘扫描耗时取决于文件数量。进入页面后可查看进度，无需反复启动。

服务只监听 `127.0.0.1`，自动选择端口，用随机会话路径隔离访问。请勿公开本机链接。再次启动会复用服务。关闭所有页面且服务空闲两小时后自动退出。旧链接过期时请重新打开应用。

网页资源和视频均随包提供。程序不向外部服务器提交数据。详细报告暂存在内存中，对比基线（时间、可用量、路径摘要和大小）以及本地服务的会话信息保存在 `~/Library/Caches/mac-storage-review/`。退出服务后可移除缓存以重置基线。不要将这个目录、扫描报告或自己的导出文件提交到 GitHub。

请助手分析时，它可能读取盘点摘要。导出的清单含所选项目的绝对路径和文件标识，请在分享前检查。执行清理需要用户另行明确授权。未核对的个人文件、聊天数据库和系统资源应保留。
