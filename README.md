# DiskLens · macOS 磁盘盘点

用本机网页找出 Mac 的空间都用在哪儿，逐层查看目录、复制路径，按风险挑选清理项。可独立运行，也可以交给 Codex 复核清单。**勾选、复制和导出都不会删除文件。**

适用于 macOS 12 或更高版本、APFS 启动盘，支持 Apple 芯片和 Intel。无需安装 Python、Node.js、Homebrew 或 Xcode。盘点可离线完成。

## 安装与使用

首次发布准备中。发布后从 [Releases](https://github.com/javasmall/DiskLens/releases) 选择一个 ZIP 即可。Skill 已包含 Mac 应用。

### 直接使用 Mac 应用

1. 用访达解压 `DiskLens-macOS.zip`，可将 `DiskLens.app` 拖到「应用程序」。
2. 双击应用，默认浏览器会打开本机网页并开始盘点。点击右上角「操作演示」可观看 20 秒示例视频。
3. 在「空间分布」点击目录查看下一级，通过导航栏复制当前目录。在「清理建议」核对项目和影响，勾选后从底栏预览、复制清理 Prompt 或导出 TXT。

### 在 Codex 中使用

1. 完整解压 `mac-storage-review.zip`，双击「安装 Skill.command」。安装器只写入当前用户的 `$CODEX_HOME/skills`，默认位置为 `~/.codex/skills/`。
2. 也可手动把解压后的 `mac-storage-review` 文件夹复制到上述目录。若已安装，请先将旧文件夹移出 skills 目录备份，安装器不会覆盖原版。
3. 在 Codex 新对话中输入下面的请求。如果列表暂未更新，重启 Codex 后重试。

> 用 $mac-storage-review 帮我盘点这台 Mac，打开网页并列出优先清理项。

选好后检查清单的路径和用途。如果决定清理，再将复制的 Prompt 发给 Codex。Skill 会重新核对文件标识、大小和进程状态。个人文件、应用及副本需另行确认。

### 首次打开与校验

此版采用本地签名，未经 Apple Developer ID 签名和公证。请确认下载来源并核对发布页提供的 SHA-256 校验值。如果 macOS 阻止打开，请参考 [Apple 官方说明](https://support.apple.com/zh-cn/guide/mac-help/mh40616/mac)。无需关闭系统安全功能。
