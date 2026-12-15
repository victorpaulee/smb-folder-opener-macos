# SMB Folder Opener · Mac 共享盘路径打开器

[简体中文](#中文) · [English](#english) · [问题反馈 / Report an issue][issue]

**同事用 Windows 发来的共享盘路径，在 Mac 上粘贴、回车，直接用访达打开。**

不用手动改斜杠，也不用从共享盘根目录逐层找文件夹。Windows UNC 路径和 Mac 的 `smb://` 链接都能粘贴到同一个输入框。

**Windows share links, straight into Finder.** Paste a UNC path or an `smb://` link and press Return. No manual conversion or clicking through nested folders.

**[下载通用版 DMG](https://github.com/victorpaulee/smb-folder-opener-macos/releases/latest/download/SMB-Folder-Opener.dmg)** · [版本与 SHA-256 校验值](https://github.com/victorpaulee/smb-folder-opener-macos/releases/latest)

## 中文

### Windows 和 Mac 混合办公，怎么打开同一个文件夹？

例如，同事发来交付素材的位置。下面两种写法都能用，任选一种粘贴即可。

| 来源 | 同一文件夹的两种路径 |
| --- | --- |
| Windows 文件资源管理器 | `\\files.example\Team Files\设计部\交付素材` |
| macOS 访达 | `smb://files.example/Team%20Files/设计部/交付素材` |

v1.0.0 会把 Windows 路径转换成 SMB 地址交给访达。当前版本还不能把 Mac 地址反向复制成 Windows 路径。

### 使用场景

以下截图均使用虚构地址。

#### 打开同事发来的 Windows 路径

直接粘贴完整路径，保留反斜杠、空格和中文目录，按回车即可。

![Windows 共享盘中的设计交付素材](docs/screenshots/windows.png)

#### 访问家里的 NAS 相册

已有 `smb://` 地址时，直接粘贴即可。下图为 macOS 深色模式。

![深色模式下打开 NAS 旅行相册](docs/screenshots/nas.png)

#### 路径不完整时怎么改？

只填服务器名会出现下图提示。请在服务器名后补上共享名，例如 `\\files.example\Team Files`。

![缺少共享名时的输入提示](docs/screenshots/invalid.png)

### 后续计划 · 让常用的共享盘路径更容易找回

以下功能尚未包含在 v1.0.0 中。

- **常用文件夹** — 固定每天都要打开的团队目录，下次点击即可访问。
- **路径历史** — 剪贴板被新内容覆盖后，仍能找回之前粘贴打开过的共享盘路径，省去翻聊天记录的时间。计划只在本机保存用户主动打开的路径，并提供清除选项。
- **逐级返回上层目录** — 从「交付素材」直接跳到「设计部」或「Team Files」，方便查看同一项目的其他文件夹。
- **双向复制** — 同一个文件夹，发给 Windows 同事时复制 UNC 路径，发给 Mac 同事时复制 SMB 链接。

### 安装

1. 打开 DMG，把 SMB Folder Opener 拖到 Applications，推出磁盘映像。
2. 从应用程序启动。此版本仅本地签名，未经 Apple 公证。如系统拦截，请核对校验值，确认信任后在系统设置的「隐私与安全性」中选择「仍要打开」。macOS 12 在「安全性与隐私」的「通用」页操作。受管理设备请遵循管理员要求。
3. 粘贴可信地址，按回车。以下为虚构示例，请换成自己的地址。

```text
\\nas.example\Team Files\项目资料
//nas.example/Team Files/项目资料
smb://nas.example/Team%20Files/项目资料
```

支持主机名、IPv4、中文目录和空格。暂不支持 IPv6、自定义端口及带登录信息的地址。

### 什么时候能免密打开？

先连接共享盘所在网络或 VPN。Finder 已连接同一服务器，或系统钥匙串有匹配的有效登录信息时，macOS 通常可以直接连接。仅登录过一次且没有保存密码，断开后仍可能要求登录。

若重复提示登录，在 Finder 按 ⌘K，输入同一服务器的 smb:// 地址，按组织规定保存密码。主机名与 IP 地址可能对应不同的登录记录。若只打开共享根目录，请检查子目录权限和名称。应用提交请求后退出，连接结果以 Finder 为准。

### 隐私与安全

应用不主动读取剪贴板、不记录历史、不提取密码、不扫描网络、没有统计服务。系统可能保存最近连接和钥匙串记录。只打开可信服务器，连接时系统可能向服务器发起身份验证。不要在公开 Issue 中粘贴真实路径、账号、内网地址或未脱敏截图。

### 从源码构建

安装 Xcode Command Line Tools，在仓库目录运行 `bash build.sh`。脚本编译两种架构、执行本机路径测试并生成 DMG 和 SHA256.txt。下载后可将这两个文件放在同一目录，运行 `shasum -a 256 -c SHA256.txt`。

### 问题反馈与贡献

[填写 GitHub Issue][issue] 时，请注明 macOS 版本、芯片类型、应用版本、虚构路径示例、操作步骤和实际结果。欢迎提交 PR。修改路径解析时请补充测试。采用 [MIT 许可证](LICENSE)。

---

## English

Paste a Windows network path into SMB Folder Opener and press Return to open the folder in Finder. The app runs on Apple silicon and Intel Macs with macOS 12 or later. The app interface is in Simplified Chinese.

**[Download the universal DMG](https://github.com/victorpaulee/smb-folder-opener-macos/releases/latest/download/SMB-Folder-Opener.dmg)** · [Release notes and SHA-256 checksum](https://github.com/victorpaulee/smb-folder-opener-macos/releases/latest)

### One shared folder, two path formats

A colleague sends you a folder location. Paste either version into the same field.

| Copied from | Path to the same folder |
| --- | --- |
| Windows File Explorer | `\\files.example\Team Files\Design\Deliverables` |
| macOS Finder | `smb://files.example/Team%20Files/Design/Deliverables` |

Version 1.0.0 converts Windows paths to SMB URLs and hands them to Finder. Copying a Mac address back as a Windows path is planned.

### Examples

All addresses below are fictional.

#### Open a Windows path from a colleague

Paste the full path as received. Keep the backslashes, spaces and Chinese folder names. Press Return or click **打开** (Open).

![Windows UNC path with spaces and Chinese folder names](docs/screenshots/windows.png)

#### Browse photos on a home NAS

Paste an existing `smb://` address directly. This example shows macOS in Dark Mode.

![NAS photo folder in Dark Mode](docs/screenshots/nas.png)

#### Fix an incomplete path

If you enter only a server name, the app displays the message below. Add the share name, for example `\\files.example\Team Files`.

![Missing share name warning](docs/screenshots/invalid.png)

### Planned features for frequent Finder users

These features are not included in v1.0.0.

- **Favorites** — Pin team folders you use every day and reopen them with a click.
- **Path history** — Find a shared folder again after another copy replaces the path on your clipboard. The plan is to store only paths you choose to open, keep them on your Mac and let you clear them.
- **Parent folders** — Jump from Deliverables straight to Design or Team Files to browse related folders.
- **Two-way copying** — Copy the same folder location as a UNC path for Windows colleagues or an SMB link for Mac colleagues.

### Installation

1. Open the DMG, drag SMB Folder Opener to Applications and eject the disk image.
2. Launch the app from Applications. This build is ad hoc signed and has not been notarized by Apple. If macOS blocks it, verify the checksum first. If you trust the download, choose **Open Anyway** in System Settings → Privacy & Security. On macOS 12, look under System Preferences → Security & Privacy → General. Follow your administrator’s policy on managed Macs.
3. Paste a trusted address and press Return. These three formats point to the same example folder.

```text
\\nas.example\Team Files\Project Photos
//nas.example/Team Files/Project Photos
smb://nas.example/Team%20Files/Project%20Photos
```

Hostnames, IPv4 addresses, spaces and Chinese folder names are supported. IPv6, custom ports and credentials embedded in URLs are unsupported.

### When can I skip the login prompt?

Connect to the network or VPN that hosts the share. macOS can usually reuse an active Finder connection or matching credentials saved in Keychain. If you signed in once without saving your password, macOS may ask again after you disconnect.

If prompted repeatedly, press **⌘K** in Finder and connect using the same server address. Save the password only if your organization allows it. A hostname and an IP address may have separate login records. If Finder opens only the share root, check the subfolder name and your access permissions. The app exits after submitting the request. Check Finder for the connection result.

### Privacy and security

The app does not automatically read the clipboard, keep a path history, retrieve passwords, scan the network or collect analytics. macOS may retain recent connections and Keychain entries. Open only trusted addresses because macOS may attempt to authenticate with the server.

### Build and verify

Install Xcode Command Line Tools and run `bash build.sh` from the repository root. The script builds both architectures, runs path tests on your Mac and creates the DMG and `SHA256.txt`. To verify a download, put both files in the same directory and run `shasum -a 256 -c SHA256.txt` there.

### Feedback and contributions

[Open a GitHub issue][issue] with your macOS version, chip type, app version, a fictional path, steps to reproduce and the result. Issues are public. Remove real server addresses, account names, private paths and identifying details from screenshots before posting.

Pull requests are welcome. Include tests for changes to path parsing. Released under the [MIT License](LICENSE).

[issue]: https://github.com/victorpaulee/smb-folder-opener-macos/issues/new
