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

复制共享路径后启动轻巧版，核对目标预览，按回车在访达打开。需要转发时，在菜单栏「路径」中选择「复制 Windows 路径」或「复制 SMB 链接」。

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

### 轻巧版 v1.1.0 · 快速找回目录

- **最近访问** — 保留最近 50 个不同的文件夹。剪贴板内容被覆盖后，可以搜索文件夹、服务器或路径。单击预览，双击或按回车打开。
- **常用 · 按次数** — 同一目录的 Windows 和 SMB 写法会合并计数。系统接受打开请求后计数，最终连接结果以访达为准。
- **上级目录** — 在预览下方选择任意上层目录，最上层为共享根目录。核对路径后按回车。
- **复制完整路径** — 单击复制原文。切换格式请使用菜单栏「路径」。
- **快捷键** — 输入框中按 ↓ 选中首条记录，Esc 关闭窗口。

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

启动时读取一次剪贴板文本，仅自动填入有效共享路径，不自动连接。应用不持续监听剪贴板，不提取密码，不上传访问记录。路径与次数保存在当前 Mac 用户的应用偏好设置中。选择「路径 → 清空历史记录」可同时清除最近和常用记录。系统可能保存最近连接和钥匙串记录。只打开可信服务器，连接时系统可能向服务器发起身份验证。不要在公开 Issue 中粘贴真实路径、账号、内网地址或未脱敏截图。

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

Copy a share path before launching the app, check the preview and press Return. To share it in another format, use **路径** (Path) → **复制 Windows 路径** (Copy Windows path) or **复制 SMB 链接** (Copy SMB link).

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

### Quick access in v1.1.0

- **最近访问 (Recent)** keeps the last 50 distinct folders. Search by folder, server or path. Click to preview, then double-click or press Return to open.
- **常用 · 按次数 (Frequent)** ranks these folders by request count. Equivalent UNC and SMB paths share a count. A request counts when macOS accepts it, even if Finder later fails to connect.
- **上级目录 (Parent folders)** lets you jump to any ancestor up to the share root. Check the preview and press Return.
- **复制完整路径 (Copy full path)** copies the input as shown. Use the Path menu for format conversion.
- **Keyboard** — Press ↓ in the input field to select the first result or Esc to close.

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

The app checks clipboard text once at launch and fills in a valid share path without connecting. It does not monitor clipboard changes, extract passwords or upload history. Paths and counts are stored in local user preferences. Choose 路径 → 清空历史记录 (Path → Clear history) to clear both lists. macOS may retain recent connections and Keychain entries. Open only trusted addresses because macOS may attempt to authenticate with the server.

### Build and verify

Install Xcode Command Line Tools and run `bash build.sh` from the repository root. The script builds both architectures, runs path tests on your Mac and creates the DMG and `SHA256.txt`. To verify a download, put both files in the same directory and run `shasum -a 256 -c SHA256.txt` there.

### Feedback and contributions

[Open a GitHub issue][issue] with your macOS version, chip type, app version, a fictional path, steps to reproduce and the result. Issues are public. Remove real server addresses, account names, private paths and identifying details from screenshots before posting.

Pull requests are welcome. Include tests for changes to path parsing. Released under the [MIT License](LICENSE).

[issue]: https://github.com/victorpaulee/smb-folder-opener-macos/issues/new
