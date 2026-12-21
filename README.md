<div align="center">

# DiskLens

**在 Mac 上找出占空间的目录，看看哪些文件值得清理。**

[下载完整 Skill][full]　·　[下载 Mac 应用][app]　·　[安装指南](#安装与使用)　·　[三种扫描模式](#三种扫描模式)　·　[首次打开被拦截](#首次打开与校验)　·　[更新记录][releases]

macOS 12+　·　Apple 芯片 / Intel　·　APFS 启动盘　·　MIT

</div>

「用户资源库怎么又大了 10 GB？」打开 DiskLens，点进目录看占用，切到「最近变化」找增长最快的文件夹，再到「清理建议」核对每一项的用途和影响。**扫描、勾选和导出都不会删除文件。**

[![DiskLens 演示：逐层查看目录，复制路径，勾选缓存并预览清单](demo.gif)][video]

[下载 20 秒操作演示][video] · 演示使用示例数据。实际盘点在本机完成，网页和视频都可以离线使用。

## 选哪个包？

| 你想怎么用 | 下载 | 解压后做什么 |
| --- | --- | --- |
| 对助手说“打开 DiskLens” | **[完整 Skill][full]**，已含应用 | 双击「安装 Skill.command」，选择助手。 |
| 不用 AI，自己看磁盘 | **[Mac 应用][app]** | 双击 `DiskLens.app`，在默认浏览器查看结果。 |
| 已装好 App，助手只接受文本技能 | **[轻量 Skill][lite]**，仅含 `SKILL.md` | 按[轻量包说明](#轻量包)导入，复用已安装的应用。 |

**第一次用 Skill，选第一行就够了。** 技能名是 `mac-storage-review`。助手根据 [SKILL.md](https://github.com/javasmall/DiskLens/blob/main/mac-storage-review/SKILL.md) 启动程序或解读结果，DiskLens 负责扫描和展示。无需另装 Python、Node.js、Homebrew 或 Xcode。GitHub 自动生成的 Source code 供开发者构建。

> [!IMPORTANT]
> 本版使用本地签名，尚未通过 Apple 公证。如果 Mac 提示无法验证 DiskLens，先点「完成」。[核对来源和校验值](#首次打开与校验)，确认信任后再到「系统设置 → 隐私与安全性 → 安全性」，点 DiskLens 右侧的「仍要打开」。[查看按钮位置](docs/first-open.svg)

## 安装与使用

下载并解压[完整 Skill][full]，双击「安装 Skill.command」，输入[对应序号](#各助手安装方式)并回车。扣子桌面端请直接按表中步骤添加文件夹。安装器只写入所选位置，已有同名技能时会停止。升级前请将旧版移到技能目录外备份。

刷新技能列表或新开一个**本机会话**，试试这句话。

```text
用 mac-storage-review 打开 DiskLens，先不要清理。
```

**不用等扫描结束。** 双击应用或让助手开始盘点，浏览器会先打开本机分析页。你可以看到扫描进度，完成后原页自动显示结果。通过 Skill 启动时，助手还会在回复中给出可点击的本机链接。网页右上角也能「复制页面链接」。链接含本次会话的访问凭据，只在这台 Mac 上使用，请勿转发。

**默认普通扫描，无需管理员授权。** 让助手盘点时，它会直接开始扫描。完成后先给出结果，再在报告链接旁问一句「需要深度扫描吗？」。不回复也能继续查看报告。即使上次做过深度扫描，下次盘点仍从普通模式开始。

只说「打开 DiskLens」会复用当前会话。在网页上点「需要深度扫描吗？」只会选中深度模式。点「开始扫描」并确认后，才会请求管理员授权。

| 你说 | 助手会做什么 |
| --- | --- |
| “这台 Mac 还剩多少空间？” | 只查容量，不打开页面。 |
| “重新扫描，列出增长最大的三个目录。” | 打开页面并刷新普通扫描，与上次普通扫描比较。 |
| “用深度扫描看看系统目录占了多少。” | 打开页面，请你在 macOS 系统弹窗中授权，完成后返回报告链接。 |
| “用增强扫描检查受限目录。” | 打开页面，先检查受保护目录能否访问。权限不足时显示操作提示。 |
| “哪些缓存可以优先清理？列出占用和影响。” | 分开说明可再生成的缓存、需确认的副本和应在应用内处理的数据。 |
| “只复核这份清单，别删文件。” | 重新核对路径、大小、文件标识和运行状态，报告变化和跳过原因。 |

## 三种扫描模式

在页面顶部选择模式，再点「开始扫描」。切换选项不会立即请求权限。磁盘名称旁的标签标明当前报告来自哪种模式。

| 模式 | 适合什么时候用 | 需要做什么 |
| --- | --- | --- |
| **普通扫描** | 日常查容量、找大文件和缓存 | 直接使用当前权限，无需管理员授权。 |
| **深度扫描** | 统计差额较大，想多看一些系统目录 | 在 macOS 弹窗中确认管理员授权。部分隐私目录可能仍受保护。 |
| **增强扫描** | 想进一步覆盖受隐私保护的目录 | 先手动开启完全磁盘访问权限，重启相关程序，再通过管理员授权。 |

![已选深度扫描，当前仍显示上一次普通扫描的示例报告](docs/scan-modes.png)

**增强扫描怎么开？** 在「系统设置 → 隐私与安全性 → 完全磁盘访问权限」中，给实际发起扫描且你信任的程序授权。双击启动时通常是 DiskLens，命令行或 Skill 启动时也可能是终端或助手。macOS 12 的入口在「系统偏好设置 → 安全性与隐私 → 隐私」。完全磁盘访问权限涉及个人数据，可在使用后撤销。授权后退出并重开相关程序，若旧服务仍在运行，可在「活动监视器」中退出 DiskLens 后重新打开。[了解 Apple 的权限设置](https://support.apple.com/zh-cn/guide/security/secddd1d86a6/web)

增强扫描会尝试打开几个受保护的目录来检查可读性，不读取其中的邮件或消息内容。检查无法确认时会停止并显示提示。个人目录始终按当前用户权限统计。程序另行核对数据卷上的 `private`、`Library`、`System` 和 `.fseventsd`，按目录采用覆盖更完整的结果，避免重复计数。深度和增强使用相同的系统统计命令，若已有完全磁盘访问权限，两者结果可能相同。即使授权，部分路径和 APFS 差额也可能无法归类。

> **只在 macOS 系统弹窗中授权。** 不要把密码发给助手或输入网页。只有固定的系统目录统计命令以管理员身份运行，网页服务、建议生成和清单复核仍以普通用户身份运行。取消授权或扫描失败时，已有报告保留并注明状态。三种模式分别记录「最近变化」，首次使用某种模式时会建立基线。

## 各助手安装方式

安装器里找不到你的工具，或安装脚本被拦截时，也可以手动复制。访达按 **⌘⇧G** 输入目标目录，把解压后的整个 **`mac-storage-review` 文件夹**放进去。完整包里 `SKILL.md` 和 `DiskLens.app` 应该在同一层。

| 序号 | 本机助手 | 安装位置或操作 |
| :---: | --- | --- |
| 5 | [千问办公](https://docs.qwenwork.cn/features/skills) | `~/.qwenworkcn/skills/`，在「扩展 → 技能」确认加载，选择本机任务。 |
| 9 | [腾讯 WorkBuddy](https://www.codebuddy.cn/docs/workbuddy/From-Beginner-to-Expert-Guide/Function-Description/Project) | 选择本机项目，粘贴项目文件夹的绝对路径。安装到该项目的 `.codebuddy/skills/`，在同一项目里调用。 |
| 手动 | [扣子 Coze 桌面端](https://docs.coze.cn/cozespace_using_skills) | 把技能文件夹留在固定位置，从「设置 → 本机技能扫描 → 管理目录」添加，再从对话的「＋ → 技能 → 从个人设备添加技能」选中。需要[本地设备能力](https://docs.coze.cn/cozespace_local_device)。 |
| 6 | [Qoder](https://docs.qoder.com/zh/extensions/skills) | `~/.qoder/skills/` |
| 7 | [CodeBuddy Code](https://www.codebuddy.cn/docs/cli/skills) | `~/.codebuddy/skills/` |
| 8 | [Qwen Code](https://qwenlm.github.io/qwen-code-docs/zh/users/features/skills/) | `~/.qwen/skills/`，与千问办公的目录不同。 |
| 1 | Codex | `~/.codex/skills/`，支持自定义 `CODEX_HOME`。 |
| 2 | [Claude Code](https://code.claude.com/docs/en/skills) | `~/.claude/skills/`，支持自定义 `CLAUDE_CONFIG_DIR`。 |
| 3 | [Gemini CLI](https://geminicli.com/docs/cli/skills/) | `~/.gemini/skills/` |
| 4 | 支持共享目录的助手 | `~/.agents/skills/` |

**兼容范围**　已在临时目录验证安装器的九个选项，尚未逐款实测桌面客户端。能识别技能的助手还需要获准在这台 Mac 上运行程序。仅有云端沙箱、文件读取权限或被企业策略限制时，请直接双击应用。WorkBuddy 的项目目录可能由 Git 跟踪，请勿将本机应用提交到共享项目。

### 轻量包

适合已经安装 DiskLens，或[技能上传入口](https://www.codebuddy.cn/docs/workbuddy/From-Beginner-to-Expert-Guide/Function-Description/Skills-Market)会过滤应用文件的用户。

1. 将 [DiskLens.app][app] 放进「应用程序」或个人目录的 `~/Applications/`，先双击确认能正常打开。
2. 下载 [mac-storage-review-lite.zip][lite]。支持单文件夹 ZIP 的工具可直接导入。只接受文档时，解压后选择里面的 `SKILL.md`。
3. 在本机会话里说“用 mac-storage-review 打开 DiskLens”。轻量包和完整包使用同一个技能名，二选一即可。

<details>
<summary>助手只能配置一条本机启动命令怎么办？</summary>

使用完整包时，把工作目录设为解压后的 `mac-storage-review` 文件夹，运行以下命令。

```sh
./DiskLens.app/Contents/MacOS/DiskLens --open
```

默认打开网页并输出本机链接。添加 `--mode normal`、`--mode deep` 或 `--mode enhanced` 可发起对应的新扫描。使用 `--status` 查看进度和当前链接。仅在明确不想打开浏览器时用 `--start` 替换 `--open`。轻量 Skill 请搭配 1.1.0 或更新版本的应用。

应用已放进系统「应用程序」目录时，也可直接运行 `open /Applications/DiskLens.app`。

</details>

## 从查看到清理

1. **找占用。** 在「空间分布」逐层点进目录，点面包屑复制当前路径。在「大文件」里可以分别复制文件和所在目录的路径。
2. **看变化。** 「最近变化」比较前后两次扫描。想查重复下载的安装包，可以查看「清理建议」里的副本和保留原件。
3. **挑项目。** 查看每项的用途、风险和占用，勾选后在底栏预览。可以复制清理 Prompt 或导出 TXT 留待复核。

只有在你明确要求执行后，能操作本机的助手才应按清单处理选定路径。个人文件、应用和副本需要单独确认。清单含绝对路径和文件标识，请先检查再分享。

<details>
<summary>为什么目录合计与系统占用不同？哪些项目会进入建议？</summary>

- APFS 共享数据块、系统保护、权限缺口和扫描期间的写入会影响统计。统计差额不能直接回收，勾选合计也不保证是实际释放的容量。
- 优先项是可以重新生成、同一应用合计至少 20 MB、扫描时未检测到相关进程的缓存。应用状态可能在扫描后改变。
- 大文件页展示常用个人目录和部分开发目录中分配空间至少 50 MB 的前 150 项。重复安装包检查仅比较下载目录顶层、本机可读且大小相同的 DMG 和 PKG，每份最多 1 GB，每轮最多 2 GB。
- 最近变化优先展示至少 10 MB 的变动，仅比较两次都能看到的目录。已消失的目录无法逐项回溯。

</details>

## 首次打开与校验

从[版本页][releases]将同一版本的 ZIP 和 SHA256SUMS.txt 下载到同一目录（[最新版校验文件][checksums]）。在终端进入这个目录，按下载的文件运行对应命令，结果应显示文件名和 `OK`。

```sh
# 完整 Skill
grep '  mac-storage-review.zip$' SHA256SUMS.txt | shasum -a 256 -c -

# Mac 应用
grep '  DiskLens-macOS.zip$' SHA256SUMS.txt | shasum -a 256 -c -

# 轻量 Skill
grep '  mac-storage-review-lite.zip$' SHA256SUMS.txt | shasum -a 256 -c -
```

校验值只帮助确认文件一致性，无法替代 Apple 公证。若系统报告恶意软件、文件损坏或校验值不一致，请停止运行。

首次打开若提示无法验证开发者，先点「完成」。仅在确认信任该版本时，按 [Apple 官方指引](https://support.apple.com/zh-cn/102445) 进入「系统设置 → 隐私与安全性」，向下滚动到「安全性」，在 DiskLens 旁点「仍要打开」并确认。无需更改全局安全设置。

![在安全性区域找到 DiskLens 右侧的仍要打开](docs/first-open.svg)

## 隐私与常见问题

**扫描结果会上传吗？** DiskLens 仅监听 `127.0.0.1`。详细报告留在内存中，基线和会话信息保存在 `~/Library/Caches/mac-storage-review/`。请勿公开会话网址。你交给 AI 助手的摘要、路径或清单按该工具的数据规则处理。

**助手能找到技能，却打不开页面？** 先在访达里双击应用。完整包检查技能文件夹内的应用，轻量包检查「应用程序」里的应用。确认能运行后，再检查会话是否连接到本机、是否有启动权限。页面链接失效时，重新打开 DiskLens 即可。本机服务空闲两小时后自动退出。

**为什么有些目录没有结果？** macOS 可能询问是否允许访问桌面、文稿或下载目录。可以拒绝，报告只统计能读取的内容。

---

[构建与发布](https://github.com/javasmall/DiskLens/blob/main/BUILD.md) · [MIT 许可](LICENSE) · [反馈问题](https://github.com/javasmall/DiskLens/issues)　提交反馈前请隐去个人路径、本机会话链接和清单。

[full]: https://github.com/javasmall/DiskLens/releases/latest/download/mac-storage-review.zip
[app]: https://github.com/javasmall/DiskLens/releases/latest/download/DiskLens-macOS.zip
[lite]: https://github.com/javasmall/DiskLens/releases/latest/download/mac-storage-review-lite.zip
[video]: https://github.com/javasmall/DiskLens/releases/download/v1.1.1/DiskLens-demo.mp4
[checksums]: https://github.com/javasmall/DiskLens/releases/latest/download/SHA256SUMS.txt
[releases]: https://github.com/javasmall/DiskLens/releases
