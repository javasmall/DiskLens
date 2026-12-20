# DiskLens · Mac 磁盘空间分析

**在 Mac 上查清空间去向，选好清理项，再决定是否动手。** DiskLens 用本机网页展示目录占用、大文件和最近变化。可以双击打开，也可以让 AI 助手通过 Skill 启动。

[**下载 Skill**](https://github.com/javasmall/DiskLens/releases/latest/download/mac-storage-review.zip)　·　[**下载 Mac 应用**](https://github.com/javasmall/DiskLens/releases/latest/download/DiskLens-macOS.zip)　·　[各助手安装方式](#各助手安装方式)　·　[首次打开被拦截](#首次打开与校验)　·　[更新记录](https://github.com/javasmall/DiskLens/releases)

macOS 12 及以上 · Apple 芯片和 Intel · APFS 启动盘 · 可离线扫描 · MIT 许可

## 选哪个包？

| 我想这样用 | 下载一个就够了 | 第一步 |
| --- | --- | --- |
| 在 AI 助手里说一句“打开 DiskLens” | [**mac-storage-review.zip**](https://github.com/javasmall/DiskLens/releases/latest/download/mac-storage-review.zip) | 解压，按[所用助手](#各助手安装方式)添加技能。包内已含 Mac 应用。 |
| 自己打开看看，暂时不用 AI | [**DiskLens-macOS.zip**](https://github.com/javasmall/DiskLens/releases/latest/download/DiskLens-macOS.zip) | 解压，双击 `DiskLens.app`，浏览器会打开本机分析页。 |

**Skill 名称为 `mac-storage-review`。** 助手读取 `SKILL.md` 来启动应用或解读结果，随包提供的 `DiskLens.app` 负责扫描和展示。无需安装 Python、Node.js、Homebrew 或 Xcode。

> [!IMPORTANT]
> 当前版本采用本地签名，尚未通过 Apple 公证。如果 Mac 提示无法验证 DiskLens，先点「完成」。[核对下载来源和校验值](#首次打开与校验)，确认信任后再到「系统设置 → 隐私与安全性 → 安全性」，点 DiskLens 旁的「仍要打开」。[查看按钮位置](docs/first-open.svg)

## 20 秒操作演示

[![DiskLens 操作演示，依次查看目录占用、复制路径、勾选缓存并预览清单](demo.gif)](https://github.com/javasmall/DiskLens/releases/download/v1.0.1/DiskLens-demo.mp4)

[下载完整 MP4](https://github.com/javasmall/DiskLens/releases/download/v1.0.1/DiskLens-demo.mp4) · 演示使用示例数据。应用右上角也可离线观看。

## 安装与使用

### 用一句话启动

1. 从 [Releases](https://github.com/javasmall/DiskLens/releases/latest) 下载 **mac-storage-review.zip**，在访达里完整解压。GitHub 自动生成的 Source code 和仓库里的源码目录都不包含编译好的应用。
2. 按下表选择一种安装方式。需要选文件夹时，选内层的 **`mac-storage-review/`**，打开它应当同时看到 [`SKILL.md`](mac-storage-review/SKILL.md) 和 `DiskLens.app`。请保留整个文件夹。
3. 在助手中刷新技能列表或新开一个本机会话，发送下面这句话。

```text
用 mac-storage-review 打开 DiskLens。只打开页面，先不要清理。
```

浏览器打开本机页面并显示扫描进度，就可以开始查看了。想让助手进一步分析，可以这样问。

```text
帮我找出占用最大的三个目录，列出可以优先清理的缓存、占用和影响。先不要删除文件。
```

### 各助手安装方式

DiskLens 需要助手能在**这台 Mac** 上运行随包提供的程序。仅支持云端执行、只能读取文档，或企业策略禁止启动本地应用的会话，无法直接完成扫描。此时仍可双击 Skill 文件夹里的 `DiskLens.app`。

#### 千问办公、WorkBuddy、扣子等桌面助手

| 工具 | 在 Mac 上怎么添加 |
| --- | --- |
| [千问办公](https://docs.qwenwork.cn/features/skills) | 将整个 `mac-storage-review` 文件夹放进 `~/.qwenworkcn/skills/`。在桌面端「扩展 → 技能」检查是否已加载，选择本机任务。 |
| [腾讯 WorkBuddy](https://www.codebuddy.cn/docs/workbuddy/From-Beginner-to-Expert-Guide/Function-Description/Skills-Market) | 使用[项目模式](https://www.codebuddy.cn/docs/workbuddy/From-Beginner-to-Expert-Guide/Function-Description/Project)时，把整个文件夹放到项目的 `.codebuddy/skills/` 下，在该项目中调用。使用「技能 → 添加技能 → 上传技能」时，先确认客户端支持保留应用文件。 |
| [扣子（Coze）桌面端](https://docs.coze.cn/cozespace_using_skills) | 在「设置 → 本机技能扫描 → 管理目录」添加技能文件夹，再从对话的「＋ → 技能 → 从个人设备添加技能」选中它。需要[本地设备能力](https://docs.coze.cn/cozespace_local_device)，并保持 Mac 和桌面端在线。 |
| [Qoder](https://docs.qoder.com/zh/extensions/skills) | 将整个文件夹放进 `~/.qoder/skills/`，在本机项目中调用。 |
| [CodeBuddy Code](https://www.codebuddy.cn/docs/cli/skills) | 将整个文件夹放进 `~/.codebuddy/skills/`。 |
| [Qwen Code](https://qwenlm.github.io/qwen-code-docs/zh/users/features/skills/) | 将整个文件夹放进 `~/.qwen/skills/`，也可使用下方安装器的选项 4。 |

在访达按 **⌘⇧G** 可输入上表中的目录路径。以千问办公为例，复制完成后应能看到 `~/.qwenworkcn/skills/mac-storage-review/SKILL.md`。

> 表中列的是各工具官方文档提供的接入方式，尚未逐款完成 DiskLens 启动实测。若上传入口只收特定格式的 ZIP，或过滤了 `.app`，请优先用本机目录方式。不要只上传 `SKILL.md`，也不要把包含安装器、说明和演示的外层 ZIP 当作单个技能导入。

#### 使用随包安装器

双击解压后的 **安装 Skill.command**，输入序号并回车。安装器只写入所选目录，遇到同名技能会停止。升级时先把原文件夹移到技能目录外备份。也可手动复制到对应目录。

| 序号 | 助手 | 默认目录 |
| --- | --- | --- |
| 1 | Codex | `~/.codex/skills/`，可用 `CODEX_HOME` 自定义 |
| 2 | [Claude Code](https://code.claude.com/docs/en/skills) | `~/.claude/skills/`，可用 `CLAUDE_CONFIG_DIR` 自定义 |
| 3 | [Gemini CLI](https://geminicli.com/docs/cli/skills/) | `~/.gemini/skills/` |
| 4 | 支持共享技能目录的助手 | `~/.agents/skills/` |

安装器的四个目录已在临时用户目录中验证，覆盖了取消、重复安装和已有文件保护。其他支持自定义本机命令的工具，可以将工作目录设为解压后的 `mac-storage-review`，使用以下命令打开页面。

```sh
./DiskLens.app/Contents/MacOS/DiskLens --open
```

## 怎么看扫描结果？

| 想知道什么 | 去哪里看 |
| --- | --- |
| 用户资源库里究竟是什么占了空间？ | **空间分布** → 逐层点进目录，在面包屑里复制当前路径。汇总分组没有单一目录。 |
| 哪些项目适合先清？ | **清理建议** → 查看用途、影响和应用运行状态。能重新生成的缓存、需核对的副本、需在应用内管理的数据会分开列出。 |
| 下载过几份相同的安装包？ | **大文件** → 查看文件位置。下载目录顶层符合条件的 DMG 和 PKG 会按内容比对，保留一份原件。 |
| 上次扫描后，哪些目录变大了？ | **最近变化** → 和上次扫描比较。首次扫描建立基线，下一次才能看到变化。 |

**勾选、复制和导出都不会删除文件。** 在底栏预览清单，确认每个路径后，再决定是否把清理 Prompt 交给本机助手。执行前应重新核对文件、大小和运行状态。个人资料、应用与副本需要单独确认。

<details>
<summary>为什么目录加起来和系统占用不同？哪些项目会进入清单？</summary>

- APFS 共享数据块、系统保护、权限缺口和扫描期间的写入都会影响统计。统计差额不能当作可回收空间，勾选合计也不等于实际释放量。
- 优先项为可重新生成、同一应用合计至少 20 MB、扫描时未检测到相关进程的缓存。运行状态只反映扫描当时的情况。
- 大文件页列出常用个人目录和部分开发目录中分配空间至少 50 MB 的前 150 项。重复安装包检查只读取本机同大小的候选文件，每份最多 1 GB，每轮最多 2 GB。
- 最近变化优先展示至少 10 MB 的变动，仅比较两次都能看到的目录。已消失的目录无法逐项回溯。

</details>

### 首次打开与校验

确认 ZIP 来自[本项目的 Releases](https://github.com/javasmall/DiskLens/releases)，将同一版本的 SHA256SUMS.txt 放在 ZIP 旁边（[最新版校验文件](https://github.com/javasmall/DiskLens/releases/latest/download/SHA256SUMS.txt)）。在终端进入下载目录，按所选文件运行其中一条命令，结果应显示文件名和 `OK`。

```sh
# Skill 安装包
grep '  mac-storage-review.zip$' SHA256SUMS.txt | shasum -a 256 -c -

# Mac 独立应用
grep '  DiskLens-macOS.zip$' SHA256SUMS.txt | shasum -a 256 -c -
```

校验值可帮助确认文件一致性，无法替代 Apple 公证。若提示文件损坏、检测到恶意软件或校验不一致，请停止运行。

首次双击后若提示无法验证开发者，点「完成」。仅在确认信任该版本时，按 [Apple 官方指引](https://support.apple.com/zh-cn/102445) 进入「系统设置 → 隐私与安全性」，向下滚动到「安全性」，在 DiskLens 旁点「仍要打开」并确认。无需更改全局安全设置。若安装脚本被单独拦截，可手动复制技能文件夹。

![在安全性区域找到 DiskLens 右侧的仍要打开](docs/first-open.svg)

## 隐私与常见问题

**扫描结果会上传吗？** DiskLens 仅监听 `127.0.0.1`，网页和视频内置在应用中。详细报告留在内存中，基线和会话信息保存在 `~/Library/Caches/mac-storage-review/`。请勿公开本机链接。若使用 AI 助手，发送给它的路径、摘要和清单会按该工具的数据规则处理。

**助手找到了技能，为什么没有打开页面？** 先在访达检查 `SKILL.md` 旁是否有完整的 `DiskLens.app`。双击它确认本机可运行，再检查助手是否在本机执行、是否允许启动应用。只有源码或缺少应用时，请重新下载 [Skill 完整包](https://github.com/javasmall/DiskLens/releases/latest/download/mac-storage-review.zip)。

**部分目录没有结果？** macOS 可能询问是否允许访问桌面、文稿或下载目录。可以拒绝，报告只统计可读取的内容。

**上次的网页打不开了？** 本机服务空闲两小时后会退出。重新打开 DiskLens 即可，端口和会话地址可能变化。

---

[构建与发布](BUILD.md) · [MIT 许可](LICENSE) · [反馈问题](https://github.com/javasmall/DiskLens/issues)　提交反馈前请隐去个人路径、清单和本机会话链接。
