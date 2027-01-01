<div align="center">

<img src="../../assets/icon/app_icon.png" width="112" alt="Keystow">

# Keystow

**離線的密碼管理工具。密碼庫加密保存在你自己的裝置上。**

[English](../../README.md) · [简体中文](../../README.zh-CN.md) · 繁體中文 · [日本語](README.ja.md) · [한국어](README.ko.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Italiano](README.it.md) · [Português (Brasil)](README.pt-BR.md) · [Türkçe](README.tr.md) · [Русский](README.ru.md) · [Tiếng Việt](README.vi.md) · [العربية](README.ar.md)

*本文為翻譯版本，內容若與[英文版](../../README.md)有出入，以英文版為準。*

[App Store（iPhone）](https://apps.apple.com/app/id6848472509) ·
[隱私權政策](https://senjanson.github.io/keystow-support/privacy.html) ·
[意見回饋](https://github.com/senjanson/keystow-support/issues) ·
[安全性](../../SECURITY.md)

</div>

<img src="../../docs/screenshots/zh-Hant/desktop-vault.webp" alt="電腦上的 Keystow：左邊是項目列表，右邊是一筆帶有驗證碼的登入資料">

## 簡介

Keystow 把登入資料、卡片、身分和安全備註存放在你裝置上的加密資料庫裡。不需要註冊帳號，也沒有 Keystow 伺服器。如果你有多部裝置，它們會透過區域網路直接互相同步。如果想在別處留一份，Keystow 可以把加密備份寫入你自己的 iCloud 雲碟或 Google Drive。

它以 Flutter 撰寫，自動填寫、macOS 小視窗和區域網路裝置搜尋則使用原生程式碼。

## 目錄

- [簡介](#簡介)
- [功能](#功能)
- [平台](#平台)
- [截圖](#截圖)
- [安全設計](#安全設計)
- [從原始碼建置](#從原始碼建置)
- [執行測試](#執行測試)
- [專案結構](#專案結構)
- [隱私權與意見回饋](#隱私權與意見回饋)
- [授權條款](#授權條款)
- [第三方素材與商標](#第三方素材與商標)

## 功能

**密碼庫**

- 登入資料、卡片、身分和安全備註，並有分類、最愛、備註和自訂欄位
- 雙重驗證（TOTP）驗證碼就顯示在登入資料旁；可以掃描 QR 碼、選擇圖片或手動輸入金鑰來加入
- 每筆登入資料都有密碼記錄；垃圾桶裡的項目會在 30 天後自動清除
- 健康報告會找出弱密碼和重複使用的密碼，全程在裝置上計算
- 每個項目都有自己的鑰匙，形狀和顏色各不相同，在列表裡一眼就能認出

**產生器**

- 隨機密碼（4–64 個字元）、密碼短語（3–8 個單字）和 PIN（4–12 位數字）

**自動填寫**

- iOS 憑證提供者延伸功能和 Android 自動填寫服務，兩者都有自己的解鎖畫面
- 驗證碼在 iOS 18 及以上版本可以直接填入，也可以在填入密碼時一併拷貝

**在你的裝置之間同步**

- 透過區域網路同步密碼庫，中間沒有伺服器
- 掃描 QR 碼配對；兩部電腦之間則比對一組 6 位數字
- 同一個項目在兩部裝置上都改過時，兩個版本都會保留，由你選擇
- 首次合併可以在 7 天內還原
- 可選用剪貼板同步，每部裝置分別設定

**備份、匯入與匯出**

- 自動加密備份到你選擇的資料夾，手機上還可以備份到 iCloud 雲碟或 Google Drive
- 可以從 Bitwarden（CSV、JSON 和有密碼保護的 JSON）、1Password（CSV 和 1PUX）、KeePass 與 KeePassXC（KDBX、XML 和 CSV）、LastPass、Dashlane、Enpass、Chrome、Edge、Firefox 和 Safari 匯入
- 匯出為加密備份，或在警告之後匯出為明文的 CSV 或 JSON

**所有平台**

- 14 種語言：阿拉伯文、中文（簡體和繁體）、英文、法文、德文、義大利文、日文、韓文、葡萄牙文、俄文、西班牙文、土耳其文和越南文
- 淺色與深色外觀，並為 iPhone Duo 和桌面視窗提供雙頁版面

## 平台

| 平台 | 狀態 | 自動填寫 | 生物辨識解鎖 | 雲端備份 | 區域網路同步 |
|---|---|---|---|---|---|
| iPhone (iOS 15.5+) | 已在 [App Store](https://apps.apple.com/app/id6848472509) 上架 | 有 | Face ID, Touch ID | iCloud Drive, Google Drive | 有 |
| Android 10+ | 可以使用，尚未在任何商店上架 | 有 | 有 | Google Drive | 有 |
| macOS 12+ | 可以使用，尚未發布 | 無 | Touch ID | 無 | 有 |
| Windows | 開發中 | 無 | 未驗證 | 無 | 有 |
| Linux | 開發中 | 無 | 無 | 無 | 有 |

- macOS 另有選單列小視窗和全域快速鍵，並會在 Mac 進入睡眠時鎖定。
- Windows 和 Linux 版由 GitHub Actions 上的自動化介面測試檢查，目前還沒有系統匣圖示、全域快速鍵和安裝程式。在同一系統上兩個 App 之間的配對已測試過；與真實手機或 Mac 的同步尚未測試。
- 在 Linux 上沒有安裝 libsecret 就無法開啟，請先安裝：Debian、Ubuntu 用 `sudo apt install libsecret-1-0`，Fedora 用 `sudo dnf install libsecret`，Arch 用 `sudo pacman -S libsecret`。
- 在 Linux 上，同步需要系統鑰匙圈（GNOME Keyring 或 KWallet），搜尋裝置需要 Avahi。

## 截圖

截圖由 App 本身的介面程式碼算繪而成，內容都是虛構的資料。

### 手機

| 密碼庫 | 項目 | 編輯 | 產生器 | 健康報告 |
|:---:|:---:|:---:|:---:|:---:|
| <img src="../../docs/screenshots/zh-Hant/phone-vault.webp" width="180" alt="密碼庫"> | <img src="../../docs/screenshots/zh-Hant/phone-detail.webp" width="180" alt="項目"> | <img src="../../docs/screenshots/zh-Hant/phone-edit.webp" width="180" alt="編輯"> | <img src="../../docs/screenshots/zh-Hant/phone-generator.webp" width="180" alt="產生器"> | <img src="../../docs/screenshots/zh-Hant/phone-health.webp" width="180" alt="健康報告"> |
| **設定** | **裝置與同步** | **備份** | **鎖定畫面** | **深色外觀** |
| <img src="../../docs/screenshots/zh-Hant/phone-settings.webp" width="180" alt="設定"> | <img src="../../docs/screenshots/zh-Hant/phone-sync.webp" width="180" alt="裝置與同步"> | <img src="../../docs/screenshots/zh-Hant/phone-backup.webp" width="180" alt="備份"> | <img src="../../docs/screenshots/zh-Hant/phone-lock.webp" width="180" alt="鎖定畫面"> | <img src="../../docs/screenshots/zh-Hant/phone-dark.webp" width="180" alt="深色外觀"> |

### 電腦

| | |
|:---:|:---:|
| <img src="../../docs/screenshots/zh-Hant/desktop-lock.webp" alt="鎖定畫面"><br>鎖定畫面 | <img src="../../docs/screenshots/zh-Hant/desktop-edit.webp" alt="編輯"><br>編輯 |
| <img src="../../docs/screenshots/zh-Hant/desktop-generator.webp" alt="產生器"><br>產生器 | <img src="../../docs/screenshots/zh-Hant/desktop-health.webp" alt="健康報告"><br>健康報告 |
| <img src="../../docs/screenshots/zh-Hant/desktop-sync.webp" alt="裝置與同步"><br>裝置與同步 | <img src="../../docs/screenshots/zh-Hant/desktop-settings.webp" alt="設定"><br>設定 |
| <img src="../../docs/screenshots/zh-Hant/desktop-backup.webp" alt="備份"><br>備份 | <img src="../../docs/screenshots/zh-Hant/desktop-restore.webp" alt="從備份回復"><br>從備份回復 |
| <img src="../../docs/screenshots/zh-Hant/desktop-dark.webp" alt="深色外觀"><br>深色外觀 | |

## 安全設計

Keystow 沒有經過第三方稽核。這一節說明程式碼目前的實際做法，歡迎審查。

### 主密碼與金鑰

- 主密碼從不儲存，也從不傳送到任何地方。如果忘記主密碼，沒有人能救回密碼庫。
- 主密碼經過 PBKDF2-HMAC-SHA256（600,000 次迭代、16 位元組隨機鹽值）得到主金鑰，再由 HKDF-SHA256 衍生出兩把獨立的 256 位元金鑰：一把用於資料庫，一把用於項目內容。見 [`key_derivation.dart`](../../lib/core/crypto/key_derivation.dart)。
- 連續輸錯 5 次之後，每次重試前都要等待：先是 30 秒，然後是 1、5 和 15 分鐘。iOS 自動填寫延伸功能共用同一個計數。

### 儲存的資料

- 整個資料庫以 [SQLCipher](https://www.zetetic.net/sqlcipher/) 加密。如果載入的 SQLite 程式庫不是 SQLCipher，App 會拒絕建立密碼庫；沒有它也打不開已加密的密碼庫。
- 項目內容（密碼、驗證碼金鑰、卡號、備註等）會再以 AES-256-GCM 加密一次，每次寫入都使用新的隨機 nonce。標題、列表裡顯示的副標題（例如使用者名稱）和分類名稱只有 SQLCipher 這一層。見 [`field_encryptor.dart`](../../lib/core/crypto/field_encryptor.dart)。
- 有兩樣東西存放在加密資料庫之外：自訂圖示的圖片，以一般檔案存放在 App 的私有資料夾；以及開啟 iOS 自動填寫後，每筆登入資料的網站和使用者名稱，由 iOS 保存，用來在鍵盤上方顯示建議。兩者都不包含密碼。
- 開啟生物辨識解鎖後，解鎖金鑰保存在系統的安全儲存區（Keychain 或 Keystore）。這項功能預設關閉，由你自行開啟。

### App 開啟期間

- 離開 App 或停止操作後，密碼庫會鎖定，預設為 30 秒。時間可以更改，也可以關閉。鎖定時會在 Dart 允許的範圍內從記憶體清除金鑰。
- 拷貝的密碼會在 30 秒後從剪貼板清除，並標記為敏感內容，讓支援此標記的系統不把它收進剪貼板記錄和雲端剪貼板。
- Android 預設禁止截圖。iOS 會在 App 切換器裡隱藏內容。

### 區域網路同步

- 每個連線都使用 [Noise 協定](https://noiseprotocol.org/)，搭配 Curve25519、ChaCha20-Poly1305 和 SHA-256。實作在 [`noise.dart`](../../lib/features/sync/transport/noise.dart)，並以公開的測試向量驗證。
- 掃描 QR 碼配對使用 `XKpsk3` 交握；QR 碼裡有對方裝置的公鑰和一次性密鑰。兩部電腦之間使用 `XX`，由你比對兩邊螢幕上的 6 位數字。
- 之後的連線使用 `IK`：雙方已知道對方的公鑰，未配對的裝置會被拒絕。
- 只有兩邊的密碼庫都解鎖時才會同步。在電腦上，只鎖定密碼庫時剪貼板同步會繼續執行；系統鎖定畫面開啟時會停止。

### 備份

- `.pvbak` 檔案是一個 ZIP，內含金鑰衍生用的鹽值，以及一份以 AES-256-GCM 加密的資料，包括你的項目、分類和自訂圖示。它在離開 App 之前就已加密，要用建立備份時的主密碼才能打開。
- 自動備份會保留最新的 3 個檔案，並在最近 7 個有備份的日子裡各保留一個。
- 只有使用 Google Drive 備份或還原時才會用到 Google 登入。

回報安全漏洞請依照 [SECURITY.md](../../SECURITY.md)，不要建立公開的 issue。

## 從原始碼建置

你需要 [Flutter](https://docs.flutter.dev/get-started/install) 3.44.9，這是本專案唯一測試過的版本。使用 [fvm](https://fvm.app/) 時，請執行 `fvm use 3.44.9`，並在下面的指令前加上 `fvm`。

```bash
flutter pub get
```

### iOS 和 macOS

你需要 Xcode 和 CocoaPods。外掛透過 CocoaPods 連結，所以建置時請關閉 Swift Package Manager：

```bash
export FLUTTER_SWIFT_PACKAGE_MANAGER=false
flutter build ios --simulator --debug
```

模擬器版不需要簽章。macOS 版和真實 iPhone 則需要你自己的 Apple 開發者團隊：

1. 把 `Signing.example.xcconfig` 拷貝為 `Signing.local.xcconfig`，填入你的 Team ID。Git 會忽略這個檔案。
2. 把 Bundle ID 換成你自己的：iOS 和 Android 是 `com.asen.password`，macOS 的寫在 `macos/Runner/Configs/AppInfo.xcconfig`。iOS 還要更換 App Group 和 iCloud 容器，自動填寫延伸功能靠 App Group 讀取密碼庫。
3. 要使用 Google Drive 備份，請建立自己的 OAuth 用戶端，並替換 `ios/Runner/Info.plist` 裡的 `GIDClientID` 和對應的 URL scheme。

接著建置 macOS 版：

```bash
flutter build macos --debug
```

偵錯版名為「Keystow Dev」，資料與正式版分開存放。

### Android

```bash
flutter build apk --release
```

沒有 `android/key.properties` 時，正式版會以偵錯金鑰簽署。Google Drive 備份需要以你的套件名稱和簽章憑證註冊的 OAuth 用戶端。設定 `KEYSTOW_DEV=1` 可以建置 ID 為 `com.asen.password.dev` 的版本，能與一般版本同時安裝。

### Windows

你需要 Visual Studio，並安裝「使用 C++ 的桌面開發」工作負載。

```bash
flutter build windows --release
```

### Linux

```bash
sudo apt-get install clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev libsecret-1-dev libssl-dev libstdc++-12-dev
flutter build linux --release
```

建置出的程式只能在 glibc 版本相同或更新的系統上執行，因此 CI 使用 Ubuntu 22.04 建置。

## 執行測試

```bash
flutter analyze lib test integration_test tool/ui_test
flutter test
```

完整測試超過 2,000 項，需要幾分鐘。在 Linux 上請先安裝 `libsqlite3-dev`。

`integration_test/` 在裝置或模擬器上執行，會檢查資料庫是否真的已加密等項目。**它會清空所在 App 的密碼庫**，所以只能用在測試安裝上。`tool/ui_test/` 以真實的滑鼠和鍵盤輸入操作桌面版；啟動方式見 `.github/workflows/` 裡的工作流程。

## 專案結構

```text
lib/
  core/        加密、資料庫、鎖定、主題、路由、桌面版外殼
  features/
    auth/        首次設定、解鎖
    vault/       項目、垃圾桶、健康報告、搜尋
    categories/  分類
    generator/   密碼、密碼短語、PIN
    sync/        配對、加密通道、合併、剪貼板
    settings/    設定、備份、匯入與匯出
  l10n/        14 種語言的文案
packages/
  lan_discovery/  在區域網路上尋找裝置
ios/AutofillExtension/  iOS 自動填寫延伸功能（Swift）
android/app/src/main/kotlin/…/autofill/  Android 自動填寫服務（Kotlin）
macos/Runner/  選單列、小視窗、全域快速鍵（Swift）
test/          單元測試與介面測試；test/fixtures 裡的金鑰和密碼是公開的測試資料
integration_test/  在裝置上執行的測試
tool/          圖示、字型、翻譯和桌面版介面測試的指令碼
```

程式碼註解以中文撰寫。

## 隱私權與意見回饋

- [隱私權政策](https://senjanson.github.io/keystow-support/privacy.html)
- 問題、錯誤和建議：[keystow-support issues](https://github.com/senjanson/keystow-support/issues)。請不要附上真實密碼、備份檔案和個人資料。
- 安全問題：[SECURITY.md](../../SECURITY.md)

## 授權條款

Keystow 以 [GNU 通用公共授權條款 v3.0](../../LICENSE) 發布。你可以使用、研究、修改和分享；如果散布修改後的版本，必須以相同的授權條款公開其原始碼。下列素材有各自的條款，不在此授權範圍內。

## 第三方素材與商標

**品牌圖示。** `assets/icons/brands/` 裡是各網站和 App 的標誌，只用來讓你認出自己的項目。這些名稱和標誌是其擁有者的商標，不在 GPL 授權範圍內；Keystow 與這些公司沒有關聯，也未獲其認可或贊助。如果你是商標擁有者，希望移除或更換，請[建立 issue](https://github.com/senjanson/keystow-support/issues)，我們會處理。

**字型。** Figtree、Geologica、JetBrains Mono、Rubik 以及 Noto Sans SC、TC、JP 和 KR，採用 SIL Open Font License 1.1。部分檔案是子集，並已改名。授權全文在 [`assets/fonts/licenses/`](../../assets/fonts/licenses/)。

**單字表。** 密碼短語產生器使用 [EFF Large Wordlist](https://www.eff.org/dice)，© Electronic Frontier Foundation，採用 [CC BY 3.0 US](https://creativecommons.org/licenses/by/3.0/us/)。移除了四個帶連字號的單字。

**SQLCipher。** © Zetetic LLC，採用 BSD 類型的授權條款。

**測試資料。** `test/fixtures/kdbx/` 裡的 KeePass 範例來自 kdbxweb，採用 [MIT 授權條款](../../test/fixtures/kdbx/LICENSE)。

Dart 和 Flutter 套件各自保有其授權條款。App 在「設定 → 關於 → 開放原始碼授權」列出全部內容。
