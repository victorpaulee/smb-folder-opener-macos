# SMB Folder Opener · Mac 共享盘路径打开器

把 Windows 发来的 UNC 路径粘贴到 Mac，按回车，用 Finder 打开对应的 NAS 或共享盘文件夹。

Open Windows UNC paths and SMB folders in macOS Finder. Universal build for Apple silicon and Intel, macOS 12+.

**[下载通用版 DMG](https://github.com/victorpaulee/smb-folder-opener-macos/releases/latest/download/SMB-Folder-Opener.dmg)** · [版本与 SHA-256 校验值](https://github.com/victorpaulee/smb-folder-opener-macos/releases/latest)

## 使用场景

以下截图均使用虚构地址。

### 打开同事发来的 Windows 路径

直接粘贴完整路径，保留反斜杠、空格和中文目录，按回车即可。

![Windows 共享盘中的设计交付素材](docs/screenshots/windows.png)

### 访问家里的 NAS 相册

已有 `smb://` 地址时，直接粘贴即可。下图为 macOS 深色模式。

![深色模式下打开 NAS 旅行相册](docs/screenshots/nas.png)

### 路径不完整时怎么改？

只填服务器名会出现下图提示。请在服务器名后补上共享名，例如 `\\files.example\Team Files`。

![缺少共享名时的输入提示](docs/screenshots/invalid.png)

## 安装

1. 打开 DMG，把 SMB Folder Opener 拖到 Applications，推出磁盘映像。
2. 从应用程序启动。此版本仅本地签名，未经 Apple 公证。如系统拦截，请核对校验值，确认信任后在系统设置的「隐私与安全性」中选择「仍要打开」。macOS 12 在「安全性与隐私」的「通用」页操作。受管理设备请遵循管理员要求。
3. 粘贴可信地址，按回车。以下为虚构示例，请换成自己的地址。

```text
\\nas.example\Team Files\项目资料
//nas.example/Team Files/项目资料
smb://nas.example/Team%20Files/项目资料
```

支持主机名、IPv4、中文目录和空格。暂不支持 IPv6、自定义端口及带登录信息的地址。

## 什么时候能免密打开？

先连接共享盘所在网络或 VPN。Finder 已连接同一服务器，或系统钥匙串有匹配的有效登录信息时，macOS 通常可以直接连接。仅登录过一次且没有保存密码，断开后仍可能要求登录。

若重复提示登录，在 Finder 按 ⌘K，输入同一服务器的 smb:// 地址，按组织规定保存密码。主机名与 IP 地址可能对应不同的登录记录。若只打开共享根目录，请检查子目录权限和名称。应用提交请求后退出，连接结果以 Finder 为准。

## 隐私与安全

应用不主动读取剪贴板、不记录历史、不提取密码、不扫描网络、没有统计服务。系统可能保存最近连接和钥匙串记录。只打开可信服务器，连接时系统可能向服务器发起身份验证。不要在公开 Issue 中粘贴真实路径、账号、内网地址或未脱敏截图。

## 从源码构建

安装 Xcode Command Line Tools，在仓库目录运行 `bash build.sh`。脚本编译两种架构、执行本机路径测试并生成 DMG 和 SHA256.txt。下载后可将这两个文件放在同一目录，运行 `shasum -a 256 -c SHA256.txt`。

欢迎提交带虚构路径和复现步骤的 Issue 或 PR。修改路径解析时请补充测试。采用 [MIT 许可证](LICENSE)。
