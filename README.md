# DiskLens · macOS 磁盘盘点

用本机网页找出 Mac 的空间都用在哪儿，逐层查看目录、复制路径，按风险挑选清理项。可独立运行，也可以交给 Codex 复核清单。**勾选、复制和导出都不会删除文件。**

**[下载 Mac 应用](https://github.com/javasmall/DiskLens/releases/latest/download/DiskLens-macOS.zip)** · **[下载 Codex Skill](https://github.com/javasmall/DiskLens/releases/latest/download/mac-storage-review.zip)** · [校验文件](https://github.com/javasmall/DiskLens/releases/latest/download/SHA256SUMS.txt) · [所有版本](https://github.com/javasmall/DiskLens/releases)

适用于 macOS 12 或更高版本、APFS 启动盘，支持 Apple 芯片和 Intel。无需 Python、Node.js、Homebrew、Xcode 或管理员权限。应用内置网页和演示，盘点可离线完成。

## 20 秒操作演示

[![用示例数据演示查看空间分布、复制目录、勾选缓存和预览清单](demo.gif)](https://github.com/javasmall/DiskLens/releases/download/v1.0.0/DiskLens-demo.mp4)

[下载完整 MP4](https://github.com/javasmall/DiskLens/releases/download/v1.0.0/DiskLens-demo.mp4) · 也可在应用右上角点击「操作演示」。视频使用示例数据。

## 安装与使用

两种方式任选一种。Skill 已包含 Mac 应用。请在 [Releases](https://github.com/javasmall/DiskLens/releases/latest) 选择下方说明中的 ZIP。GitHub 自动生成的 Source code 只供开发者构建。

### 直接使用 Mac 应用

1. 下载 [DiskLens-macOS.zip](https://github.com/javasmall/DiskLens/releases/latest/download/DiskLens-macOS.zip)，用访达解压。
2. 双击 `DiskLens.app`，默认浏览器会打开本机网页并开始盘点。也可将应用拖到「应用程序」。
3. 在「空间分布」点击目录查看下一级。在「清理建议」核对项目和影响，勾选后从底栏预览、复制清理 Prompt 或导出 TXT。查看和导出无需 Codex。

### 在 Codex 中使用

1. 下载并完整解压 [mac-storage-review.zip](https://github.com/javasmall/DiskLens/releases/latest/download/mac-storage-review.zip)，双击「安装 Skill.command」。安装器只写入当前用户的 `$CODEX_HOME/skills`，默认位置为 `~/.codex/skills/`。
2. 也可手动把解压后的 `mac-storage-review` 文件夹复制到上述目录。若已安装，请先将旧文件夹移出 skills 目录备份，安装器不会覆盖原版。
3. 在 Codex 新对话中输入下面的请求。如果列表暂未更新，重启 Codex 后重试。

> 用 $mac-storage-review 帮我盘点这台 Mac，打开网页并列出优先清理项。

选好后检查清单的路径和用途。如果决定清理，再将复制的 Prompt 发给 Codex。Skill 会重新核对文件标识、大小和进程状态。个人文件、应用及副本需另行确认。

### 首次打开与校验

**v1.0.0 使用本地签名，尚未通过 Apple 公证。** 如果首次打开时提示“Apple 无法验证 DiskLens”，先点「完成」。请确认下载自本仓库的 [Releases](https://github.com/javasmall/DiskLens/releases)，并按下方步骤核对 ZIP。校验值可帮助判断下载文件是否一致，无法替代 Apple 的安全检查。

确认信任这个版本后，可按 [Apple 官方指引](https://support.apple.com/zh-cn/102445) 操作。在尝试打开应用后，进入「系统设置 → 隐私与安全性」，找到 DiskLens 对应的「仍要打开」，按提示确认。以后通常可以直接双击该应用。不要关闭系统安全功能。如果系统提示软件会损害电脑、文件已损坏或校验值不一致，请停止运行。

只需要盘点时，直接打开 `DiskLens.app` 即可。安装 Skill 时若独立脚本被拦截，也可按上方说明手动复制整个文件夹。

把 [SHA256SUMS.txt](https://github.com/javasmall/DiskLens/releases/latest/download/SHA256SUMS.txt) 和同一版本的 ZIP 放在同一目录。在终端进入该目录并运行对应命令，输出应为文件名和 `OK`。

```sh
# Mac 应用
grep '  DiskLens-macOS.zip$' SHA256SUMS.txt | shasum -a 256 -c -

# Codex Skill
grep '  mac-storage-review.zip$' SHA256SUMS.txt | shasum -a 256 -c -
```

## 如何读结果

- **空间分布**　点击目录名下钻，在导航栏复制当前目录。在大文件详情中可以分别复制文件路径和所在目录。汇总分组没有单一目录。
- **清理建议**　可再生成、按应用合计至少 20 MB 且扫描时未检测到相关进程的缓存优先显示。其他缓存、需确认的副本和应用内管理项分开列出。进程检测仅供参考。聊天媒体不参加批量选择。
- **大文件**　扫描常用个人目录和部分开发目录，列出分配空间至少 50 MB 的前 150 项。对下载目录顶层、同大小且已在本机的大型 DMG/PKG 计算内容摘要，每份最多 1 GB，每轮最多 2 GB。只提出多余副本，保留原件。
- **最近变化**　比较上次和本次仍可见的目录，优先显示变化至少 10 MB 的子目录。首次扫描建立基线。已消失的目录不会逐项回溯。
- **统计差额**　目录大小是分配块估算。APFS 共享数据块、系统保护及扫描期间的写入会影响统计。差额不能按容量直接回收。勾选项的大小也不保证等于实际释放量。

## 共享和许可

可免费使用、修改和再分发，保留 [MIT 许可声明](LICENSE)。如需从源码构建，请看[构建和发布](https://github.com/javasmall/DiskLens/blob/main/BUILD.md)。程序不要求注册或联网激活。Codex 账号与相关服务由使用者自行选择。

## 隐私和排障

首次扫描时 macOS 可能询问是否允许访问桌面、文稿或下载目录。可拒绝，结果只涵盖可读取内容。全盘扫描耗时取决于文件数量。进入页面后可查看进度，无需反复启动。

服务只监听 `127.0.0.1`，自动选择端口，用随机会话路径隔离访问。请勿公开本机链接。再次启动会复用服务。关闭所有页面且服务空闲两小时后自动退出。旧链接过期时请重新打开应用。

网页资源和视频均随包提供。程序不向外部服务器提交数据。详细报告暂存在内存中，对比基线（时间、可用量、路径摘要和大小）以及本地服务的会话信息保存在 `~/Library/Caches/mac-storage-review/`。退出服务后可移除缓存以重置基线。不要将这个目录、扫描报告或自己的导出文件提交到 GitHub。

使用 Codex 时，助手会读取盘点摘要来回答你的问题。导出的清单含所选项目的绝对路径和文件标识，请在分享前检查。执行清理需要用户另行明确授权。未核对的个人文件、聊天数据库和系统资源应保留。
