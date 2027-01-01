<div align="center">

<img src="../../assets/icon/app_icon.png" width="112" alt="Keystow">

# Keystow

**オフラインのパスワードマネージャ。保管庫は暗号化され、あなたのデバイスの中だけに保存されます。**

[English](../../README.md) · [简体中文](../../README.zh-CN.md) · [繁體中文](README.zh-Hant.md) · 日本語 · [한국어](README.ko.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Italiano](README.it.md) · [Português (Brasil)](README.pt-BR.md) · [Türkçe](README.tr.md) · [Русский](README.ru.md) · [Tiếng Việt](README.vi.md) · [العربية](README.ar.md)

*この文書は翻訳です。[英語版](../../README.md)と内容が異なる場合は、英語版が優先されます。*

[App Store（iPhone）](https://apps.apple.com/app/id6848472509) ·
[プライバシーポリシー](https://senjanson.github.io/keystow-support/privacy.html) ·
[フィードバック](https://github.com/senjanson/keystow-support/issues) ·
[セキュリティ](../../SECURITY.md)

</div>

<img src="../../docs/screenshots/ja/desktop-vault.webp" alt="デスクトップ版の Keystow。左に項目の一覧、右に確認コード付きのログイン">

## 概要

Keystow は、ログイン、カード、個人情報、セキュアメモを、デバイス上の暗号化されたデータベースに保存します。アカウントの作成は不要で、Keystow のサーバもありません。複数のデバイスを使う場合は、ローカルネットワークで直接同期します。別の場所にも控えを置きたい場合は、暗号化したバックアップを自分の iCloud Drive や Google Drive に保存できます。

Flutter で書かれており、自動入力、macOS のクイックパネル、ローカルネットワークでのデバイス検出にはネイティブコードを使っています。

## 目次

- [概要](#概要)
- [機能](#機能)
- [対応プラットフォーム](#対応プラットフォーム)
- [スクリーンショット](#スクリーンショット)
- [セキュリティ設計](#セキュリティ設計)
- [ソースからビルドする](#ソースからビルドする)
- [テストの実行](#テストの実行)
- [プロジェクトの構成](#プロジェクトの構成)
- [プライバシーとフィードバック](#プライバシーとフィードバック)
- [ライセンス](#ライセンス)
- [第三者の素材と商標](#第三者の素材と商標)

## 機能

**保管庫**

- ログイン、カード、個人情報、セキュアメモ。カテゴリ、お気に入り、メモ、カスタムフィールドに対応
- 2ファクタ認証（TOTP）の確認コードをログインと並べて表示。QR コードの読み取り、画像の選択、キーの入力で追加できます
- ログインごとのパスワードの履歴と、30 日後に自動で空になるゴミ箱
- 弱いパスワードと使い回しのパスワードを見つける安全性レポート。計算はデバイス上で行います
- 項目ごとに形と色の違う鍵が付くので、一覧ですぐに見分けられます

**ジェネレータ**

- ランダムなパスワード（4–64 文字）、パスフレーズ（3–8 語）、PIN（4–12 桁）

**自動入力**

- iOS の資格情報プロバイダ拡張機能と Android の自動入力サービス。どちらも専用のロック解除画面があります
- 確認コードは、iOS 18 以降では自動入力でき、パスワードの入力時にコピーすることもできます

**デバイス間の同期**

- ローカルネットワークで保管庫を同期。間にサーバは入りません
- QR コードを読み取ってペアリング。2 台のコンピュータ間では 6 桁の数字を見比べます
- 同じ項目が両方のデバイスで変更されていた場合は、両方の版を残し、どちらにするかを選べます
- 最初の統合は 7 日以内なら取り消せます
- クリップボード同期は任意で、デバイスごとに設定できます

**バックアップ、読み込み、書き出し**

- 選んだフォルダへの暗号化バックアップを自動で作成。スマートフォンでは iCloud Drive や Google Drive にも保存できます
- Bitwarden（CSV、JSON、パスワード保護された JSON）、1Password（CSV、1PUX）、KeePass と KeePassXC（KDBX、XML、CSV）、LastPass、Dashlane、Enpass、Chrome、Edge、Firefox、Safari から読み込めます
- 暗号化バックアップとして書き出せるほか、警告を確認したうえで平文の CSV や JSON にも書き出せます

**共通**

- 14 言語：アラビア語、中国語（簡体字と繁体字）、英語、フランス語、ドイツ語、イタリア語、日本語、韓国語、ポルトガル語、ロシア語、スペイン語、トルコ語、ベトナム語
- ライトとダークの外観モード。iPhone Duo とデスクトップのウインドウでは 2 ページのレイアウトになります

## 対応プラットフォーム

| プラットフォーム | 状況 | 自動入力 | 生体認証でロック解除 | クラウドバックアップ | ローカルネットワーク同期 |
|---|---|---|---|---|---|
| iPhone (iOS 15.5+) | [App Store](https://apps.apple.com/app/id6848472509) で公開中 | あり | Face ID, Touch ID | iCloud Drive, Google Drive | あり |
| Android 10+ | 動作します。ストアには未公開 | あり | あり | Google Drive | あり |
| macOS 12+ | 動作します。未リリース | なし | Touch ID | なし | あり |
| Windows | 開発中 | なし | 未確認 | なし | あり |
| Linux | 開発中 | なし | なし | なし | あり |

- macOS では、グローバルショートカットで開けるメニューバーのクイックパネルも使えます。Mac がスリープするとロックされます。
- Windows 版と Linux 版は、GitHub Actions の自動 UI テストで確認しています。トレイアイコン、グローバルショートカット、インストーラはまだありません。同じ OS 上の 2 つのアプリ間でのペアリングはテスト済みですが、実際のスマートフォンや Mac との同期は未確認です。
- Linux では libsecret がないとアプリが起動しません。先にインストールしてください：Debian と Ubuntu は `sudo apt install libsecret-1-0`、Fedora は `sudo dnf install libsecret`、Arch は `sudo pacman -S libsecret`。
- Linux で同期を使うには、システムのキーリング（GNOME Keyring または KWallet）と、デバイス検出用の Avahi が必要です。

## スクリーンショット

スクリーンショットは、アプリ自身の画面コードに架空のデータを入れて描画したものです。

### スマートフォン

| 保管庫 | 項目 | 編集 | ジェネレータ | 安全性レポート |
|:---:|:---:|:---:|:---:|:---:|
| <img src="../../docs/screenshots/ja/phone-vault.webp" width="180" alt="保管庫"> | <img src="../../docs/screenshots/ja/phone-detail.webp" width="180" alt="項目"> | <img src="../../docs/screenshots/ja/phone-edit.webp" width="180" alt="編集"> | <img src="../../docs/screenshots/ja/phone-generator.webp" width="180" alt="ジェネレータ"> | <img src="../../docs/screenshots/ja/phone-health.webp" width="180" alt="安全性レポート"> |
| **設定** | **デバイスと同期** | **バックアップ** | **ロック画面** | **ダーク** |
| <img src="../../docs/screenshots/ja/phone-settings.webp" width="180" alt="設定"> | <img src="../../docs/screenshots/ja/phone-sync.webp" width="180" alt="デバイスと同期"> | <img src="../../docs/screenshots/ja/phone-backup.webp" width="180" alt="バックアップ"> | <img src="../../docs/screenshots/ja/phone-lock.webp" width="180" alt="ロック画面"> | <img src="../../docs/screenshots/ja/phone-dark.webp" width="180" alt="ダーク"> |

### デスクトップ

| | |
|:---:|:---:|
| <img src="../../docs/screenshots/ja/desktop-lock.webp" alt="ロック画面"><br>ロック画面 | <img src="../../docs/screenshots/ja/desktop-edit.webp" alt="編集"><br>編集 |
| <img src="../../docs/screenshots/ja/desktop-generator.webp" alt="ジェネレータ"><br>ジェネレータ | <img src="../../docs/screenshots/ja/desktop-health.webp" alt="安全性レポート"><br>安全性レポート |
| <img src="../../docs/screenshots/ja/desktop-sync.webp" alt="デバイスと同期"><br>デバイスと同期 | <img src="../../docs/screenshots/ja/desktop-settings.webp" alt="設定"><br>設定 |
| <img src="../../docs/screenshots/ja/desktop-backup.webp" alt="バックアップ"><br>バックアップ | <img src="../../docs/screenshots/ja/desktop-restore.webp" alt="バックアップから復元"><br>バックアップから復元 |
| <img src="../../docs/screenshots/ja/desktop-dark.webp" alt="ダーク"><br>ダーク | |

## セキュリティ設計

Keystow は第三者による監査を受けていません。ここでは現在のコードが実際に行っていることを説明します。レビューを歓迎します。

### マスターパスワードと鍵

- マスターパスワードは保存せず、どこにも送信しません。忘れた場合、保管庫を復旧できる人は誰もいません。
- マスターパスワードから PBKDF2-HMAC-SHA256（600,000 回の反復、16 バイトのランダムなソルト）でマスター鍵を作り、HKDF-SHA256 で 2 つの独立した 256 ビットの鍵を導出します。1 つはデータベース用、もう 1 つは項目の内容用です。[`key_derivation.dart`](../../lib/core/crypto/key_derivation.dart) を参照してください。
- 続けて 5 回間違えると、次に試すまでの待ち時間が入ります。最初は 30 秒、その後は 1 分、5 分、15 分です。iOS の自動入力拡張機能も同じ回数を共有します。

### 保存されているデータ

- データベース全体を [SQLCipher](https://www.zetetic.net/sqlcipher/) で暗号化します。読み込んだ SQLite ライブラリが SQLCipher でない場合、アプリは保管庫の作成を拒否します。暗号化された保管庫は SQLCipher なしでは開けません。
- 項目の内容（パスワード、確認コードのキー、カード番号、メモなど）は、書き込みのたびに新しいランダムな nonce を使い、AES-256-GCM でもう一度暗号化します。タイトル、一覧に表示されるサブタイトル（ユーザ名など）、カテゴリ名は SQLCipher の層だけです。[`field_encryptor.dart`](../../lib/core/crypto/field_encryptor.dart) を参照してください。
- 暗号化されたデータベースの外に保存されるものが 2 種類あります。カスタムアイコンの画像は、アプリ専用フォルダに通常のファイルとして保存されます。iOS の自動入力をオンにすると、各ログインの Webサイトとユーザ名を iOS が保持し、キーボードの上に候補を表示するために使います。どちらにもパスワードは含まれません。
- 生体認証でのロック解除をオンにすると、解除用の鍵はシステムの安全な保管領域（Keychain または Keystore）に保存されます。自分でオンにするまではオフです。

### アプリを開いている間

- アプリを離れるか操作をやめると、保管庫はロックされます。初期設定は 30 秒で、時間の変更やオフにすることもできます。ロック時には、Dart で可能な範囲で鍵をメモリから消去します。
- コピーしたパスワードは 30 秒後にクリップボードから消去されます。また、機密情報の印を付けるので、対応するシステムではクリップボードの履歴やクラウドクリップボードに残りません。
- Android では、初期設定でスクリーンショットを禁止しています。iOS では、アプリスイッチャーで内容を隠します。

### ローカルネットワーク同期

- すべての接続に [Noise プロトコル](https://noiseprotocol.org/)（Curve25519、ChaCha20-Poly1305、SHA-256）を使います。実装は [`noise.dart`](../../lib/features/sync/transport/noise.dart) にあり、公開されているテストベクタで検証しています。
- QR コードでのペアリングには `XKpsk3` ハンドシェイクを使います。コードには相手のデバイスの公開鍵と一度だけ使う秘密の値が入っています。2 台のコンピュータ間では `XX` を使い、両方の画面に出る 6 桁の数字を見比べます。
- その後の接続には `IK` を使います。互いに相手の公開鍵を知っているため、ペアリングしていないデバイスは拒否されます。
- 同期するのは、両方の保管庫のロックが解除されている間だけです。コンピュータでは、保管庫だけがロックされている間もクリップボード同期は続き、システムのロック画面が表示されている間は止まります。

### バックアップ

- `.pvbak` ファイルは ZIP で、鍵導出用のソルトと、項目、カテゴリ、カスタムアイコンを AES-256-GCM で暗号化した 1 つのデータが入っています。アプリの外に出る前に暗号化され、開くには作成時のマスターパスワードが必要です。
- 自動バックアップは、新しい 3 個のファイルに加えて、バックアップのある直近 7 日分を 1 日 1 個ずつ残します。
- Google へのサインインは、Google Drive へのバックアップと Google Drive からの復元にだけ使います。

脆弱性の報告は [SECURITY.md](../../SECURITY.md) の手順に従ってください。公開の issue は作成しないでください。

## ソースからビルドする

[Flutter](https://docs.flutter.dev/get-started/install) 3.44.9 が必要です。このプロジェクトでテストしているのはこのバージョンだけです。[fvm](https://fvm.app/) を使う場合は `fvm use 3.44.9` を実行し、以下のコマンドの前に `fvm` を付けてください。

```bash
flutter pub get
```

### iOS と macOS

Xcode と CocoaPods が必要です。プラグインは CocoaPods でリンクするため、ビルド時は Swift Package Manager をオフにします。

```bash
export FLUTTER_SWIFT_PACKAGE_MANAGER=false
flutter build ios --simulator --debug
```

シミュレータ用のビルドに署名は不要です。macOS 版と実機の iPhone には、自分の Apple Developer チームが必要です。

1. `Signing.example.xcconfig` を `Signing.local.xcconfig` という名前でコピーし、自分の Team ID を記入します。このファイルは Git の対象外です。
2. Bundle ID を自分のものに置き換えます。iOS と Android は `com.asen.password`、macOS は `macos/Runner/Configs/AppInfo.xcconfig` に書かれています。iOS では App Group と iCloud コンテナも置き換えてください。自動入力拡張機能は App Group を通じて保管庫を読み取ります。
3. Google Drive へのバックアップを使うには、自分の OAuth クライアントを作成し、`ios/Runner/Info.plist` の `GIDClientID` と対応する URL スキームを置き換えます。

続いて macOS 版をビルドします。

```bash
flutter build macos --debug
```

デバッグ版の名前は「Keystow Dev」で、データはリリース版とは別に保存されます。

### Android

```bash
flutter build apk --release
```

`android/key.properties` がない場合、リリースビルドはデバッグ用の鍵で署名されます。Google Drive へのバックアップには、自分のパッケージ名と署名証明書で登録した OAuth クライアントが必要です。`KEYSTOW_DEV=1` を設定すると、ID が `com.asen.password.dev` の版をビルドでき、通常版と並べてインストールできます。

### Windows

Visual Studio と「C++ によるデスクトップ開発」ワークロードが必要です。

```bash
flutter build windows --release
```

### Linux

```bash
sudo apt-get install clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev libsecret-1-dev libssl-dev libstdc++-12-dev
flutter build linux --release
```

ビルドしたものは、glibc が同じかそれより新しいシステムでしか動きません。そのため CI では Ubuntu 22.04 でビルドしています。

## テストの実行

```bash
flutter analyze lib test integration_test tool/ui_test
flutter test
```

テストは全部で 2,000 件以上あり、数分かかります。Linux では先に `libsqlite3-dev` をインストールしてください。

`integration_test/` はデバイスやシミュレータで実行し、データベースが本当に暗号化されているかなどを確認します。**実行したアプリの保管庫は消去されます**。必ずテスト用のインストールで使ってください。`tool/ui_test/` は実際のマウスとキーボードの入力でデスクトップ版を操作します。起動方法は `.github/workflows/` のワークフローを参照してください。

## プロジェクトの構成

```text
lib/
  core/        暗号化、データベース、ロック、テーマ、ルーティング、デスクトップ用の外枠
  features/
    auth/        初期設定、ロック解除
    vault/       項目、ゴミ箱、安全性レポート、検索
    categories/  カテゴリ
    generator/   パスワード、パスフレーズ、PIN
    sync/        ペアリング、暗号化通信路、統合、クリップボード
    settings/    設定、バックアップ、読み込みと書き出し
  l10n/        14 言語の文言
packages/
  lan_discovery/  ローカルネットワーク上のデバイスを探す
ios/AutofillExtension/  iOS の自動入力拡張機能（Swift）
android/app/src/main/kotlin/…/autofill/  Android の自動入力サービス（Kotlin）
macos/Runner/  メニューバー、クイックパネル、グローバルショートカット（Swift）
test/          単体テストとウィジェットテスト。test/fixtures の鍵とパスワードは公開のテストデータ
integration_test/  デバイス上で実行するテスト
tool/          アイコン、フォント、翻訳、デスクトップ UI テスト用のスクリプト
```

コードのコメントは中国語で書かれています。

## プライバシーとフィードバック

- [プライバシーポリシー](https://senjanson.github.io/keystow-support/privacy.html)
- 質問、不具合、アイデア：[keystow-support issues](https://github.com/senjanson/keystow-support/issues)。実際のパスワード、バックアップファイル、個人情報は書かないでください。
- セキュリティの問題：[SECURITY.md](../../SECURITY.md)

## ライセンス

Keystow は [GNU General Public License v3.0](../../LICENSE) で公開しています。使用、研究、変更、共有ができます。変更した版を配布する場合は、同じライセンスでソースコードを公開しなければなりません。以下に挙げる素材にはそれぞれの条件があり、このライセンスの対象外です。

## 第三者の素材と商標

**ブランドアイコン。** `assets/icons/brands/` には Web サイトやアプリのロゴが入っています。自分の項目を見分けるためだけに使っています。名称とロゴは各所有者の商標で、GPL の対象外です。Keystow はこれらの企業と提携しておらず、承認や後援も受けていません。商標の所有者で削除や変更を希望する場合は、[issue を作成](https://github.com/senjanson/keystow-support/issues)してください。対応します。

**フォント。** Figtree、Geologica、JetBrains Mono、Rubik、Noto Sans SC、TC、JP、KR。SIL Open Font License 1.1 に基づきます。一部はサブセット化し、名前を変えています。ライセンスの全文は [`assets/fonts/licenses/`](../../assets/fonts/licenses/) にあります。

**単語リスト。** パスフレーズの生成には [EFF Large Wordlist](https://www.eff.org/dice)（© Electronic Frontier Foundation、[CC BY 3.0 US](https://creativecommons.org/licenses/by/3.0/us/)）を使っています。ハイフンを含む四つの単語を除きました。

**SQLCipher。** © Zetetic LLC。BSD 形式のライセンスです。

**テストデータ。** `test/fixtures/kdbx/` の KeePass サンプルは kdbxweb のもので、[MIT ライセンス](../../test/fixtures/kdbx/LICENSE)です。

Dart と Flutter のパッケージには、それぞれのライセンスが適用されます。アプリの「設定 → 情報 → オープンソースライセンス」ですべて確認できます。
