<div align="center">

<img src="assets/icon/app_icon.png" width="112" alt="Keystow 图标">

# Keystow

**离线的密码管理器。密码库加密保存在你自己的设备上。**

[English](README.md) · 简体中文 · [繁體中文](docs/readme/README.zh-Hant.md) · [日本語](docs/readme/README.ja.md) · [한국어](docs/readme/README.ko.md) · [Deutsch](docs/readme/README.de.md) · [Français](docs/readme/README.fr.md) · [Español](docs/readme/README.es.md) · [Italiano](docs/readme/README.it.md) · [Português (Brasil)](docs/readme/README.pt-BR.md) · [Türkçe](docs/readme/README.tr.md) · [Русский](docs/readme/README.ru.md) · [Tiếng Việt](docs/readme/README.vi.md) · [العربية](docs/readme/README.ar.md)

[App Store（iPhone）](https://apps.apple.com/app/id6848472509) ·
[隐私政策](https://senjanson.github.io/keystow-support/privacy.html) ·
[反馈](https://github.com/senjanson/keystow-support/issues) ·
[安全](SECURITY.md#安全策略)

</div>

<img src="docs/screenshots/zh/desktop-vault.webp" alt="电脑上的 Keystow：左边是条目列表，右边是一个带验证码的登录">

## 简介

Keystow 把登录、银行卡、身份信息和安全笔记存在你设备上的加密数据库里。不用注册账号，也没有 Keystow 服务器。有多台设备时，它们在局域网里直接互相同步。想在别处留一份，可以让 Keystow 把加密备份写到你自己的 iCloud 云盘或 Google Drive。

界面用 Flutter 写成，自动填充、macOS 小窗和局域网发现是原生代码。

## 目录

- [功能](#功能)
- [支持的平台](#支持的平台)
- [截图](#截图)
- [安全设计](#安全设计)
- [从源码构建](#从源码构建)
- [运行测试](#运行测试)
- [目录结构](#目录结构)
- [隐私和反馈](#隐私和反馈)
- [许可证](#许可证)
- [第三方素材和商标](#第三方素材和商标)

## 功能

**密码库**

- 登录、银行卡、身份、安全笔记，可以分类、收藏、写备注、加自定义字段
- 两步验证码（TOTP）和登录放在一起，扫二维码、选图片或手动输入密钥都能添加
- 每个登录都有密码历史，废纸篓里的条目 30 天后自动删除
- 健康报告找出弱密码和重复使用的密码，只在本机计算
- 每个条目都有一把自己的钥匙，形状和颜色各不相同，在列表里一眼就能认出来

**生成器**

- 随机密码（4–64 位）、助记词（3–8 个词）、数字码（4–12 位）

**自动填充**

- iOS 自动填充扩展和 Android 自动填充服务，各有自己的解锁界面
- iOS 18 及以上可以直接填验证码，也可以在填密码时顺便复制验证码

**设备之间同步**

- 密码库在局域网里同步，中间没有服务器
- 扫二维码配对，两台电脑之间核对 6 位数字
- 同一个条目在两台设备上都改过时，两个版本都留着，由你选
- 第一次合并在 7 天内可以撤销
- 可以打开剪贴板同步，每台设备单独设置

**备份、导入和导出**

- 自动把加密备份写到你选的文件夹，手机上还可以写到 iCloud 云盘或 Google Drive
- 可以导入 Bitwarden（CSV、JSON、带密码的 JSON）、1Password（CSV、1PUX）、KeePass 和 KeePassXC（KDBX、XML、CSV）、LastPass、Dashlane、Enpass、Chrome、Edge、Firefox、Safari 的数据
- 可以导出加密备份；看过提醒后，也可以导出明文 CSV 或 JSON

**所有平台**

- 14 种语言：阿拉伯语、德语、俄语、法语、韩语、葡萄牙语、日语、土耳其语、西班牙语、意大利语、英语、越南语、简体中文、繁体中文
- 浅色和深色主题，iPhone Duo 和电脑窗口用左右两页的布局

## 支持的平台

| 平台 | 状态 | 自动填充 | 生物识别解锁 | 云备份 | 局域网同步 |
|---|---|---|---|---|---|
| iPhone（iOS 15.5 及以上） | 已在 [App Store](https://apps.apple.com/app/id6848472509) 上架 | 有 | 面容 ID、触控 ID | iCloud 云盘、Google Drive | 有 |
| Android 10 及以上 | 能用，还没有上架任何商店 | 有 | 有 | Google Drive | 有 |
| macOS 12 及以上 | 能用，还没有发布 | 没有 | 触控 ID | 没有 | 有 |
| Windows | 开发中 | 没有 | 没有 | 没有 | 有 |
| Linux | 开发中 | 没有 | 没有 | 没有 | 有 |

- macOS 版还有菜单栏小窗和全局快捷键，Mac 睡眠时自动锁定。
- Windows 和 Linux 版在 GitHub Actions 上做自动界面测试，还没有托盘图标、全局快捷键和安装包。同一个系统里两个 App 互相配对测过，和真实的手机、Mac 同步没有测过。
- 在 Linux 上没装 libsecret 就打不开，要先装好：Debian、Ubuntu 用 `sudo apt install libsecret-1-0`，Fedora 用 `sudo dnf install libsecret`，Arch 用 `sudo pacman -S libsecret`。
- 在 Linux 上同步要有系统密钥环（GNOME 密钥环或 KWallet），发现设备要有 Avahi。

## 截图

截图由 App 自己的界面代码渲染，里面都是假数据。

### 手机

| 密码库 | 详情 | 编辑 | 生成器 | 健康报告 |
|:---:|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/zh/phone-vault.webp" width="180" alt="密码库列表"> | <img src="docs/screenshots/zh/phone-detail.webp" width="180" alt="登录详情和验证码"> | <img src="docs/screenshots/zh/phone-edit.webp" width="180" alt="编辑登录"> | <img src="docs/screenshots/zh/phone-generator.webp" width="180" alt="密码生成器"> | <img src="docs/screenshots/zh/phone-health.webp" width="180" alt="密码健康报告"> |
| **设置** | **设备与同步** | **备份** | **锁屏** | **深色主题** |
| <img src="docs/screenshots/zh/phone-settings.webp" width="180" alt="设置"> | <img src="docs/screenshots/zh/phone-sync.webp" width="180" alt="配对过的设备"> | <img src="docs/screenshots/zh/phone-backup.webp" width="180" alt="备份设置"> | <img src="docs/screenshots/zh/phone-lock.webp" width="180" alt="锁屏"> | <img src="docs/screenshots/zh/phone-dark.webp" width="180" alt="深色主题的密码库"> |

### 电脑

| | |
|:---:|:---:|
| <img src="docs/screenshots/zh/desktop-lock.webp" alt="锁屏"><br>锁屏 | <img src="docs/screenshots/zh/desktop-edit.webp" alt="编辑登录"><br>编辑 |
| <img src="docs/screenshots/zh/desktop-generator.webp" alt="密码生成器"><br>生成器 | <img src="docs/screenshots/zh/desktop-health.webp" alt="密码健康报告"><br>健康报告 |
| <img src="docs/screenshots/zh/desktop-sync.webp" alt="配对过的设备"><br>设备与同步 | <img src="docs/screenshots/zh/desktop-settings.webp" alt="设置"><br>设置 |
| <img src="docs/screenshots/zh/desktop-backup.webp" alt="备份设置"><br>备份 | <img src="docs/screenshots/zh/desktop-restore.webp" alt="从备份恢复"><br>从备份恢复 |
| <img src="docs/screenshots/zh/desktop-dark.webp" alt="深色主题的密码库"><br>深色主题 | |

## 安全设计

Keystow 没有做过第三方安全审计。下面写的是代码现在的做法，欢迎审查。

### 主密码和密钥

- 主密码不保存，也不会发到任何地方。忘了主密码，谁也打不开密码库。
- 用 PBKDF2-HMAC-SHA256（60 万次迭代、16 字节随机盐）从主密码算出主密钥，再用 HKDF-SHA256 派生两把独立的 256 位密钥：一把给数据库，一把给条目内容。见 [`key_derivation.dart`](lib/core/crypto/key_derivation.dart)。
- 连续输错 5 次后，每次再试之前都要等：先是 30 秒，然后是 1、5、15 分钟。iOS 自动填充扩展和 App 共用同一份计数。

### 存储

- 整个数据库用 [SQLCipher](https://www.zetetic.net/sqlcipher/) 加密。加载到的 SQLite 不是 SQLCipher 时，App 拒绝新建密码库，已经加密的密码库也打不开。
- 条目内容（密码、验证码密钥、卡号、备注等）再用 AES-256-GCM 加密一次，每次写入都用新的随机数。标题、列表里显示的副标题（比如用户名）和分类名只有 SQLCipher 这一层。见 [`field_encryptor.dart`](lib/core/crypto/field_encryptor.dart)。
- 有两样东西存在加密数据库之外：自定义图标是 App 私有目录里的普通图片文件；打开 iOS 自动填充后，每个登录的网站和用户名会交给 iOS，用来在键盘上方显示建议。这两样都不含密码。
- 打开生物识别解锁后，解锁用的密钥存在系统的安全存储里（钥匙串或 Keystore）。默认关闭，由你打开。

### 使用时

- 离开 App 或停止操作后，密码库会锁定，默认 30 秒，时间可以改，也可以关掉。锁定时在 Dart 允许的范围内把密钥从内存里清零。
- 复制的密码 30 秒后从剪贴板清除，并带上敏感标记，系统支持时不会进剪贴板历史和云剪贴板。
- Android 默认禁止截屏。iOS 在任务切换器里遮住内容。

### 局域网同步

- 每个连接都用 [Noise 协议](https://noiseprotocol.org/)加密，算法是 Curve25519、ChaCha20-Poly1305、SHA-256。实现见 [`noise.dart`](lib/features/sync/transport/noise.dart)，用公开的测试向量核对过。
- 扫码配对用 `XKpsk3` 握手，二维码里有对方的公钥和一次性密钥。两台电脑之间用 `XX`，由你核对两边屏幕上的 6 位数字。
- 以后重连用 `IK`：双方都已经存着对方的公钥，没配对过的设备会被拒绝。
- 两边的密码库都解锁时才同步。在电脑上，只锁了密码库时剪贴板同步会继续；系统锁屏时停止。

### 备份

- `.pvbak` 是一个 ZIP，里面有派生密钥用的盐和一份 AES-256-GCM 加密的内容，包括条目、分类和自定义图标。离开 App 之前就已经加密，要用做备份时的主密码打开。
- 自动备份保留最近 3 份，再加最近 7 个有备份的日子各 1 份。
- 只有使用 Google Drive 备份或恢复时才会用到 Google 登录。

发现漏洞请按 [SECURITY.md](SECURITY.md#安全策略) 报告，不要发公开的 issue。

## 从源码构建

需要 [Flutter](https://docs.flutter.dev/get-started/install) 3.44.9，这个项目只在这个版本上测过。用 [fvm](https://fvm.app/) 时先运行 `fvm use 3.44.9`，再在下面的命令前加上 `fvm`。

```bash
flutter pub get
```

### iOS 和 macOS

需要 Xcode 和 CocoaPods。插件通过 CocoaPods 链接，构建时要关掉 Swift Package Manager：

```bash
export FLUTTER_SWIFT_PACKAGE_MANAGER=false
flutter build ios --simulator --debug
```

在模拟器上运行不用签名。构建 macOS 版，或者装到真 iPhone 上，要有自己的 Apple 开发者团队：

1. 把 `Signing.example.xcconfig` 复制成 `Signing.local.xcconfig`，填上你的 Team ID。Git 会忽略这个文件。
2. 把包名换成你自己的：iOS 和 Android 是 `com.asen.password`，macOS 的写在 `macos/Runner/Configs/AppInfo.xcconfig` 里。iOS 还要换 App Group 和 iCloud 容器，自动填充扩展靠 App Group 读取密码库。
3. 要用 Google Drive 备份时，建一个自己的 OAuth 客户端，替换 `ios/Runner/Info.plist` 里的 `GIDClientID` 和对应的 URL scheme。

然后构建 macOS 版：

```bash
flutter build macos --debug
```

调试版叫“Keystow Dev”，数据和正式版分开存放。

### Android

```bash
flutter build apk --release
```

没有 `android/key.properties` 时，正式版用调试密钥签名。Google Drive 备份要按你的包名和签名证书登记 OAuth 客户端。设置 `KEYSTOW_DEV=1` 会构建出包名为 `com.asen.password.dev` 的版本，可以和普通版装在一起。

### Windows

需要 Visual Studio，并装上“使用 C++ 的桌面开发”。

```bash
flutter build windows --release
```

### Linux

```bash
sudo apt-get install clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev libsecret-1-dev libssl-dev libstdc++-12-dev
flutter build linux --release
```

构建出来的程序只能在 glibc 版本相同或更新的系统上运行，所以 CI 用 Ubuntu 22.04 构建。

## 运行测试

```bash
flutter analyze lib test integration_test tool/ui_test
flutter test
```

全部测试有 2000 多项，要跑几分钟。在 Linux 上先装 `libsqlite3-dev`。

`integration_test/` 在真机或模拟器上运行，其中会检查数据库是不是真的加密了。**它会清空所在 App 的密码库**，只能在测试用的安装上跑。`tool/ui_test/` 用真实的鼠标和键盘输入操作电脑版，启动方法见 `.github/workflows/`。

## 目录结构

```text
lib/
  core/        加密、数据库、锁定、主题、路由、电脑窗口
  features/
    auth/        首次设置、解锁
    vault/       条目、废纸篓、健康报告、搜索
    categories/  分类
    generator/   密码、助记词、数字码
    sync/        配对、加密通道、合并、剪贴板
    settings/    设置、备份、导入和导出
  l10n/        14 种语言的文案
packages/
  lan_discovery/  在局域网里发现设备
ios/AutofillExtension/  iOS 自动填充扩展（Swift）
android/app/src/main/kotlin/…/autofill/  Android 自动填充服务（Kotlin）
macos/Runner/  菜单栏、小窗、全局快捷键（Swift）
test/          单元测试和界面测试；test/fixtures 里的密钥和密码是公开的测试数据
integration_test/  在设备上运行的测试
tool/          图标、字体、翻译和电脑版界面测试的脚本
```

代码注释是中文。

## 隐私和反馈

- [隐私政策](https://senjanson.github.io/keystow-support/privacy.html)
- 问题、错误和建议：[keystow-support 的 issues](https://github.com/senjanson/keystow-support/issues)。请不要贴真实的密码、备份文件和个人信息。
- 安全问题：[SECURITY.md](SECURITY.md#安全策略)

## 许可证

Keystow 以 [GNU 通用公共许可证第 3 版（GPL-3.0）](LICENSE)发布。你可以使用、研究、修改和分享；分发修改版时，必须用同样的许可证公开源代码。下面列出的素材各有自己的条款，不在这个许可证的范围内。

## 第三方素材和商标

**品牌图标。** `assets/icons/brands/` 里是各个网站和 App 的标志，只用来让你认出自己的条目。这些名称和标志是各自所有者的商标，不在 GPL 的范围内。Keystow 和这些公司没有关联，也没有得到它们的认可或赞助。如果你是商标所有者，希望移除或更换，请[提一个 issue](https://github.com/senjanson/keystow-support/issues)，我们会处理。

**字体。** Figtree、Geologica、JetBrains Mono、Rubik 和 Noto Sans SC、TC、JP、KR，使用 SIL 开放字体许可证 1.1。部分文件是子集，并且改了名字。许可证原文在 [`assets/fonts/licenses/`](assets/fonts/licenses/)。

**词表。** 助记词用的是 [EFF Large Wordlist](https://www.eff.org/dice)，© Electronic Frontier Foundation，使用 [CC BY 3.0 US](https://creativecommons.org/licenses/by/3.0/us/)。去掉了 4 个带连字符的词。

**SQLCipher。** © Zetetic LLC，使用 BSD 风格的许可证。

**测试数据。** `test/fixtures/kdbx/` 里的 KeePass 样本来自 kdbxweb，使用 [MIT 许可证](test/fixtures/kdbx/LICENSE)。

Dart 和 Flutter 的各个包保留自己的许可证，在 App 的“设置 → 关于 → 开源许可”里可以看到完整列表。
