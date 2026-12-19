# 构建与发布

普通用户直接使用已打包的应用。以下命令供维护者在 macOS 上使用，需安装 Apple 命令行开发工具与支持 Swift 5.10 的 SDK，或兼容的新版本。仓库不依赖第三方 Swift 包。

1. 修改 `Sources/` 或 `Web/`，不要直接编辑已签名的应用包。发布新版请同步更新 `Sources/Support.swift` 中的版本和 `tools/Info.plist` 的两个版本字段，以免重复使用旧进程。
2. 在仓库根目录执行下列命令，生成 arm64 和 x86_64 通用程序。测试使用临时样本并读取当前 APFS 容量，不做全盘扫描。

```sh
bash tools/build.sh
bash tools/test.sh
bash tools/package.sh
(cd dist && shasum -a 256 -c SHA256SUMS.txt)
```

3. `dist/DiskLens-macOS.zip` 为单独的应用，`dist/mac-storage-review.zip` 为带安装器的 Skill。发布到 GitHub Releases 时上传两个包、演示视频 `DiskLens-demo.mp4` 及校验文件 `SHA256SUMS.txt`。已编译的应用随 Release 下载包分发。源码检出后先运行构建脚本，安装包会保留可执行权限。不要上传 .build、密钥、个人扫描结果或整台电脑的 skills 目录。

## Developer ID 签名和 Apple 公证

默认构建用 ad hoc 本地签名。面向公众正式发布时，建议在有 Developer ID Application 证书和已配置的 notarytool 钥匙串配置的 Mac 上执行以下步骤。设置 `SIGN_IDENTITY` 和 `NOTARY_PROFILE` 环境变量，不将证书或凭据写入仓库。

```sh
: "${SIGN_IDENTITY:?需要 Developer ID Application 证书}"
: "${NOTARY_PROFILE:?需要本机钥匙串中的公证配置}"
export SIGN_IDENTITY
bash tools/build.sh
bash tools/test.sh
app=mac-storage-review/DiskLens.app
ditto -c -k --keepParent "$app" .build/notary.zip
xcrun notarytool submit .build/notary.zip --keychain-profile "$NOTARY_PROFILE" --wait
```

确认结果为 Accepted 后再运行以下命令。

```sh
xcrun stapler staple mac-storage-review/DiskLens.app
xcrun stapler validate mac-storage-review/DiskLens.app
spctl --assess --type execute --verbose mac-storage-review/DiskLens.app
bash tools/package.sh
```

公证后请更新 README 的签名说明。只分发最终生成的 ZIP，勿在签名后再次修改应用资源。另见 [Apple 公证文档](https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution)。

## 本机接口

在 `mac-storage-review/` 里以 `./DiskLens.app/Contents/MacOS/DiskLens` 调用。参数包括 `--capacity`、`--start`、`--open`、`--status`、`--summary` 和 `--check 文件路径`。启动时可加 `--refresh` 请求新扫描。`--summary` 在结果未就绪时返回状态并以 3 退出。`--check` 重新扫描并只读校验，遇到跳过项以 2 退出。不会运行清理命令。
