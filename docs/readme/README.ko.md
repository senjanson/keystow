<div align="center">

<img src="../../assets/icon/app_icon.png" width="112" alt="Keystow">

# Keystow

**오프라인 비밀번호 관리자. 보관함은 암호화되어 내 기기에만 저장됩니다.**

[English](../../README.md) · [简体中文](../../README.zh-CN.md) · [繁體中文](README.zh-Hant.md) · [日本語](README.ja.md) · 한국어 · [Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Italiano](README.it.md) · [Português (Brasil)](README.pt-BR.md) · [Türkçe](README.tr.md) · [Русский](README.ru.md) · [Tiếng Việt](README.vi.md) · [العربية](README.ar.md)

*이 문서는 번역본입니다. [영어판](../../README.md)과 내용이 다르면 영어판이 우선합니다.*

[App Store(iPhone)](https://apps.apple.com/app/id6848472509) ·
[개인정보 처리방침](https://senjanson.github.io/keystow-support/privacy.html) ·
[의견 보내기](https://github.com/senjanson/keystow-support/issues) ·
[보안](../../SECURITY.md)

</div>

<img src="../../docs/screenshots/ko/desktop-vault.webp" alt="데스크톱의 Keystow. 왼쪽은 항목 목록, 오른쪽은 인증 코드가 있는 로그인">

## 소개

Keystow는 로그인, 카드, 신원, 보안 메모를 기기에 있는 암호화된 데이터베이스에 저장합니다. 계정을 만들 필요가 없고 Keystow 서버도 없습니다. 여러 기기를 쓰면 로컬 네트워크에서 서로 직접 동기화합니다. 다른 곳에도 사본을 두고 싶다면 암호화된 백업을 내 iCloud Drive나 Google Drive에 저장할 수 있습니다.

Flutter로 작성했으며 자동 완성, macOS 빠른 패널, 로컬 네트워크 기기 검색에는 네이티브 코드를 사용합니다.

## 목차

- [소개](#소개)
- [기능](#기능)
- [플랫폼](#플랫폼)
- [스크린샷](#스크린샷)
- [보안 설계](#보안-설계)
- [소스에서 빌드하기](#소스에서-빌드하기)
- [테스트 실행](#테스트-실행)
- [프로젝트 구조](#프로젝트-구조)
- [개인정보와 의견](#개인정보와-의견)
- [라이선스](#라이선스)
- [제3자 자료와 상표](#제3자-자료와-상표)

## 기능

**보관함**

- 로그인, 카드, 신원, 보안 메모와 카테고리, 즐겨찾기, 메모, 사용자 지정 필드
- 이중 인증(TOTP) 코드를 로그인과 함께 표시. QR 코드 스캔, 이미지 선택, 키 직접 입력으로 추가
- 로그인별 비밀번호 기록과 30일이 지나면 자동으로 비워지는 휴지통
- 약한 비밀번호와 재사용한 비밀번호를 찾아 주는 상태 보고서. 계산은 기기에서만 이루어집니다
- 항목마다 모양과 색이 다른 열쇠가 있어 목록에서 쉽게 알아볼 수 있습니다

**생성기**

- 무작위 비밀번호(4–64자), 암호 문구(3–8단어), PIN(4–12자리)

**자동 완성**

- iOS 자격 증명 제공자 확장 프로그램과 Android 자동 완성 서비스. 둘 다 전용 잠금 해제 화면이 있습니다
- 인증 코드는 iOS 18 이상에서 자동으로 채울 수 있고, 비밀번호를 채울 때 함께 복사할 수도 있습니다

**내 기기 간 동기화**

- 중간 서버 없이 로컬 네트워크로 보관함 동기화
- QR 코드를 스캔해 페어링하거나, 두 컴퓨터 사이에서는 6자리 숫자를 비교해 페어링
- 같은 항목을 두 기기에서 모두 바꿨다면 두 버전을 모두 보관하고 직접 고르게 합니다
- 첫 병합은 7일 안에 실행 취소할 수 있습니다
- 클립보드 동기화는 선택 사항이며 기기마다 따로 설정합니다

**백업, 가져오기, 내보내기**

- 선택한 폴더에 암호화된 백업을 자동으로 저장. 휴대폰에서는 iCloud Drive나 Google Drive에도 저장
- Bitwarden(CSV, JSON, 비밀번호로 보호된 JSON), 1Password(CSV, 1PUX), KeePass와 KeePassXC(KDBX, XML, CSV), LastPass, Dashlane, Enpass, Chrome, Edge, Firefox, Safari에서 가져오기
- 암호화된 백업으로 내보내거나, 경고를 확인한 뒤 평문 CSV 또는 JSON으로 내보내기

**공통**

- 14개 언어: 아랍어, 중국어(간체, 번체), 영어, 프랑스어, 독일어, 이탈리아어, 일본어, 한국어, 포르투갈어, 러시아어, 스페인어, 튀르키예어, 베트남어
- 라이트 및 다크 모드, iPhone Duo와 데스크톱 윈도우를 위한 두 페이지 레이아웃

## 플랫폼

| 플랫폼 | 상태 | 자동 완성 | 생체 인증 잠금 해제 | 클라우드 백업 | 로컬 네트워크 동기화 |
|---|---|---|---|---|---|
| iPhone (iOS 15.5+) | [App Store](https://apps.apple.com/app/id6848472509)에 출시됨 | 지원 | Face ID, Touch ID | iCloud Drive, Google Drive | 지원 |
| Android 10+ | 작동함, 아직 스토어에 없음 | 지원 | 지원 | Google Drive | 지원 |
| macOS 12+ | 작동함, 아직 출시 전 | 미지원 | Touch ID | 미지원 | 지원 |
| Windows | 개발 중 | 미지원 | 확인 안 됨 | 미지원 | 지원 |
| Linux | 개발 중 | 미지원 | 미지원 | 미지원 | 지원 |

- macOS에는 전역 단축키로 여는 메뉴 막대 빠른 패널도 있으며, Mac이 잠자기에 들어가면 잠깁니다.
- Windows 및 Linux 빌드는 GitHub Actions의 자동 UI 테스트로 확인합니다. 트레이 아이콘, 전역 단축키, 설치 프로그램은 아직 없습니다. 같은 시스템의 두 앱 사이의 페어링은 테스트했지만, 실제 휴대폰이나 Mac과의 동기화는 아직 테스트하지 않았습니다.
- Linux에서는 libsecret이 없으면 앱이 실행되지 않습니다. 먼저 설치하세요: Debian과 Ubuntu는 `sudo apt install libsecret-1-0`, Fedora는 `sudo dnf install libsecret`, Arch는 `sudo pacman -S libsecret`.
- Linux에서 동기화하려면 시스템 키링(GNOME Keyring 또는 KWallet)과 기기 검색용 Avahi가 필요합니다.

## 스크린샷

스크린샷은 앱의 실제 화면 코드에 가상의 데이터를 넣어 렌더링한 것입니다.

### 휴대폰

| 보관함 | 항목 | 편집 | 생성기 | 상태 보고서 |
|:---:|:---:|:---:|:---:|:---:|
| <img src="../../docs/screenshots/ko/phone-vault.webp" width="180" alt="보관함"> | <img src="../../docs/screenshots/ko/phone-detail.webp" width="180" alt="항목"> | <img src="../../docs/screenshots/ko/phone-edit.webp" width="180" alt="편집"> | <img src="../../docs/screenshots/ko/phone-generator.webp" width="180" alt="생성기"> | <img src="../../docs/screenshots/ko/phone-health.webp" width="180" alt="상태 보고서"> |
| **설정** | **기기 및 동기화** | **백업** | **잠금 화면** | **다크 모드** |
| <img src="../../docs/screenshots/ko/phone-settings.webp" width="180" alt="설정"> | <img src="../../docs/screenshots/ko/phone-sync.webp" width="180" alt="기기 및 동기화"> | <img src="../../docs/screenshots/ko/phone-backup.webp" width="180" alt="백업"> | <img src="../../docs/screenshots/ko/phone-lock.webp" width="180" alt="잠금 화면"> | <img src="../../docs/screenshots/ko/phone-dark.webp" width="180" alt="다크 모드"> |

### 데스크톱

| | |
|:---:|:---:|
| <img src="../../docs/screenshots/ko/desktop-lock.webp" alt="잠금 화면"><br>잠금 화면 | <img src="../../docs/screenshots/ko/desktop-edit.webp" alt="편집"><br>편집 |
| <img src="../../docs/screenshots/ko/desktop-generator.webp" alt="생성기"><br>생성기 | <img src="../../docs/screenshots/ko/desktop-health.webp" alt="상태 보고서"><br>상태 보고서 |
| <img src="../../docs/screenshots/ko/desktop-sync.webp" alt="기기 및 동기화"><br>기기 및 동기화 | <img src="../../docs/screenshots/ko/desktop-settings.webp" alt="설정"><br>설정 |
| <img src="../../docs/screenshots/ko/desktop-backup.webp" alt="백업"><br>백업 | <img src="../../docs/screenshots/ko/desktop-restore.webp" alt="백업에서 복원"><br>백업에서 복원 |
| <img src="../../docs/screenshots/ko/desktop-dark.webp" alt="다크 모드"><br>다크 모드 | |

## 보안 설계

Keystow는 제3자 감사를 받지 않았습니다. 이 절은 현재 코드가 실제로 하는 일을 설명합니다. 검토를 환영합니다.

### 마스터 비밀번호와 키

- 마스터 비밀번호는 저장하지 않으며 어디로도 보내지 않습니다. 잊어버리면 누구도 보관함을 복구할 수 없습니다.
- 마스터 비밀번호를 PBKDF2-HMAC-SHA256(600,000회 반복, 16바이트 무작위 솔트)으로 처리해 마스터 키를 만들고, HKDF-SHA256으로 서로 다른 256비트 키 두 개를 파생합니다. 하나는 데이터베이스용, 하나는 항목 내용용입니다. [`key_derivation.dart`](../../lib/core/crypto/key_derivation.dart)를 참고하세요.
- 연속으로 5번 틀리면 다시 시도할 때마다 기다려야 합니다. 처음에는 30초, 그다음은 1분, 5분, 15분입니다. iOS 자동 완성 확장 프로그램도 같은 횟수를 공유합니다.

### 저장된 데이터

- 데이터베이스 전체를 [SQLCipher](https://www.zetetic.net/sqlcipher/)로 암호화합니다. 불러온 SQLite 라이브러리가 SQLCipher가 아니면 앱은 보관함 생성을 거부하며, 암호화된 보관함은 SQLCipher 없이는 열 수 없습니다.
- 항목 내용(비밀번호, 인증 코드 키, 카드 번호, 메모 등)은 저장할 때마다 새로운 무작위 nonce를 사용해 AES-256-GCM으로 한 번 더 암호화합니다. 제목, 목록에 보이는 부제목(사용자 이름 등), 카테고리 이름에는 SQLCipher 계층만 적용됩니다. [`field_encryptor.dart`](../../lib/core/crypto/field_encryptor.dart)를 참고하세요.
- 암호화된 데이터베이스 밖에 저장되는 것이 두 가지 있습니다. 사용자 지정 아이콘 이미지는 앱의 비공개 폴더에 일반 파일로 저장됩니다. iOS 자동 완성을 켜면 각 로그인의 웹 사이트와 사용자 이름을 iOS가 보관해 키보드 위에 제안을 표시합니다. 둘 다 비밀번호는 포함하지 않습니다.
- 생체 인증 잠금 해제를 켜면 잠금 해제 키는 시스템의 보안 저장소(Keychain 또는 Keystore)에 보관됩니다. 직접 켜기 전까지는 꺼져 있습니다.

### 앱을 사용하는 동안

- 앱을 벗어나거나 사용을 멈추면 보관함이 잠깁니다. 기본값은 30초이며, 시간을 바꾸거나 끌 수 있습니다. 잠글 때 Dart가 허용하는 범위에서 메모리의 키를 지웁니다.
- 복사한 비밀번호는 30초 후 클립보드에서 지워집니다. 민감한 정보로 표시되므로, 이를 지원하는 시스템에서는 클립보드 기록과 클라우드 클립보드에 남지 않습니다.
- Android에서는 기본적으로 스크린샷을 차단합니다. iOS에서는 앱 전환기에서 내용을 가립니다.

### 로컬 네트워크 동기화

- 모든 연결은 Curve25519, ChaCha20-Poly1305, SHA-256을 쓰는 [Noise 프로토콜](https://noiseprotocol.org/)을 사용합니다. 구현은 [`noise.dart`](../../lib/features/sync/transport/noise.dart)에 있으며 공개된 테스트 벡터로 검증합니다.
- QR 코드 페어링은 `XKpsk3` 핸드셰이크를 사용합니다. 코드에는 상대 기기의 공개 키와 일회용 비밀값이 들어 있습니다. 컴퓨터 두 대는 `XX`를 사용하며, 두 화면에 나온 6자리 숫자를 직접 비교합니다.
- 이후의 연결은 `IK`를 사용합니다. 서로 상대의 공개 키를 이미 알고 있으며, 페어링하지 않은 기기는 거부합니다.
- 두 보관함이 모두 잠금 해제된 동안에만 동기화합니다. 컴퓨터에서는 보관함만 잠긴 동안에는 클립보드 동기화가 계속되고, 시스템 잠금 화면이 켜져 있는 동안에는 멈춥니다.

### 백업

- `.pvbak` 파일은 ZIP이며, 키 파생용 솔트와 항목, 카테고리, 사용자 지정 아이콘을 AES-256-GCM으로 암호화한 데이터 하나가 들어 있습니다. 앱을 벗어나기 전에 암호화되며, 백업을 만들 당시의 마스터 비밀번호로 열 수 있습니다.
- 자동 백업은 최신 파일 3개와, 백업이 있는 최근 7일에 대해 하루에 하나씩 보관합니다.
- Google 로그인은 Google Drive에 백업하거나 Google Drive에서 복원할 때만 사용합니다.

취약점은 [SECURITY.md](../../SECURITY.md)의 안내에 따라 신고해 주세요. 공개 이슈는 만들지 마세요.

## 소스에서 빌드하기

[Flutter](https://docs.flutter.dev/get-started/install) 3.44.9가 필요합니다. 이 프로젝트에서 테스트한 유일한 버전입니다. [fvm](https://fvm.app/)을 쓴다면 `fvm use 3.44.9`를 실행하고 아래 명령 앞에 `fvm`을 붙이세요.

```bash
flutter pub get
```

### iOS와 macOS

Xcode와 CocoaPods가 필요합니다. 플러그인은 CocoaPods로 연결하므로 빌드할 때는 Swift Package Manager를 끄세요.

```bash
export FLUTTER_SWIFT_PACKAGE_MANAGER=false
flutter build ios --simulator --debug
```

시뮬레이터 빌드에는 서명이 필요 없습니다. macOS와 실제 iPhone에는 본인의 Apple Developer 팀이 필요합니다.

1. `Signing.example.xcconfig`를 `Signing.local.xcconfig`로 복사하고 Team ID를 입력합니다. 이 파일은 Git에서 제외됩니다.
2. Bundle ID를 본인 것으로 바꿉니다. iOS와 Android는 `com.asen.password`이고, macOS는 `macos/Runner/Configs/AppInfo.xcconfig`에 있습니다. iOS에서는 App Group과 iCloud 컨테이너도 바꾸세요. 자동 완성 확장 프로그램은 App Group을 통해 보관함을 읽습니다.
3. Google Drive 백업을 쓰려면 OAuth 클라이언트를 직접 만들고 `ios/Runner/Info.plist`의 `GIDClientID`와 해당 URL 스킴을 바꾸세요.

이제 macOS용으로 빌드합니다.

```bash
flutter build macos --debug
```

디버그 빌드의 이름은 “Keystow Dev”이며 데이터를 출시 버전과 따로 보관합니다.

### Android

```bash
flutter build apk --release
```

`android/key.properties`가 없으면 릴리스 빌드는 디버그 키로 서명됩니다. Google Drive 백업에는 본인의 패키지 이름과 서명 인증서로 등록한 OAuth 클라이언트가 필요합니다. `KEYSTOW_DEV=1`을 설정하면 ID가 `com.asen.password.dev`인 버전을 빌드하며, 일반 버전과 함께 설치할 수 있습니다.

### Windows

Visual Studio와 “C++를 사용한 데스크톱 개발” 워크로드가 필요합니다.

```bash
flutter build windows --release
```

### Linux

```bash
sudo apt-get install clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev libsecret-1-dev libssl-dev libstdc++-12-dev
flutter build linux --release
```

빌드한 앱은 glibc 버전이 같거나 더 높은 시스템에서만 실행됩니다. 그래서 CI는 Ubuntu 22.04에서 빌드합니다.

## 테스트 실행

```bash
flutter analyze lib test integration_test tool/ui_test
flutter test
```

전체 테스트는 2,000개가 넘고 몇 분이 걸립니다. Linux에서는 먼저 `libsqlite3-dev`를 설치하세요.

`integration_test/`는 기기나 시뮬레이터에서 실행하며, 데이터베이스가 실제로 암호화되었는지 등을 확인합니다. **실행한 앱의 보관함을 지우므로** 테스트용으로 설치한 앱에서만 사용하세요. `tool/ui_test/`는 실제 마우스와 키보드 입력으로 데스크톱 앱을 조작합니다. 시작 방법은 `.github/workflows/`의 워크플로에서 볼 수 있습니다.

## 프로젝트 구조

```text
lib/
  core/        암호화, 데이터베이스, 잠금, 테마, 라우팅, 데스크톱 셸
  features/
    auth/        첫 설정, 잠금 해제
    vault/       항목, 휴지통, 상태 보고서, 검색
    categories/  카테고리
    generator/   비밀번호, 암호 문구, PIN
    sync/        페어링, 암호화 채널, 병합, 클립보드
    settings/    설정, 백업, 가져오기와 내보내기
  l10n/        14개 언어의 문구
packages/
  lan_discovery/  로컬 네트워크에서 기기 찾기
ios/AutofillExtension/  iOS 자동 완성 확장 프로그램(Swift)
android/app/src/main/kotlin/…/autofill/  Android 자동 완성 서비스(Kotlin)
macos/Runner/  메뉴 막대, 빠른 패널, 전역 단축키(Swift)
test/          단위 및 위젯 테스트. test/fixtures의 키와 비밀번호는 공개 테스트 데이터
integration_test/  기기에서 실행하는 테스트
tool/          아이콘, 글꼴, 번역, 데스크톱 UI 테스트용 스크립트
```

코드 주석은 중국어로 작성되어 있습니다.

## 개인정보와 의견

- [개인정보 처리방침](https://senjanson.github.io/keystow-support/privacy.html)
- 질문, 버그, 아이디어: [keystow-support 이슈](https://github.com/senjanson/keystow-support/issues). 실제 비밀번호, 백업 파일, 개인정보는 올리지 마세요.
- 보안 문제: [SECURITY.md](../../SECURITY.md)

## 라이선스

Keystow는 [GNU General Public License v3.0](../../LICENSE)으로 배포합니다. 사용, 연구, 수정, 공유할 수 있으며, 수정한 버전을 배포하면 같은 라이선스로 소스 코드를 공개해야 합니다. 아래 자료에는 각각의 조건이 있으며 이 라이선스가 적용되지 않습니다.

## 제3자 자료와 상표

**브랜드 아이콘.** `assets/icons/brands/`에는 웹 사이트와 앱의 로고가 있으며, 내 항목을 알아보는 용도로만 사용합니다. 이름과 로고는 각 소유자의 상표이고 GPL이 적용되지 않습니다. Keystow는 이 회사들과 제휴하지 않았으며 보증이나 후원도 받지 않았습니다. 상표 소유자로서 삭제나 변경을 원하면 [이슈를 열어](https://github.com/senjanson/keystow-support/issues) 주세요. 처리하겠습니다.

**글꼴.** Figtree, Geologica, JetBrains Mono, Rubik, Noto Sans SC, TC, JP, KR. SIL Open Font License 1.1을 따릅니다. 일부 파일은 서브셋이며 이름을 바꾸었습니다. 라이선스 전문은 [`assets/fonts/licenses/`](../../assets/fonts/licenses/)에 있습니다.

**단어 목록.** 암호 문구 생성기는 [EFF Large Wordlist](https://www.eff.org/dice)(© Electronic Frontier Foundation, [CC BY 3.0 US](https://creativecommons.org/licenses/by/3.0/us/))를 사용합니다. 하이픈이 든 단어 네 개를 제외했습니다.

**SQLCipher.** © Zetetic LLC. BSD 방식의 라이선스를 따릅니다.

**테스트 데이터.** `test/fixtures/kdbx/`의 KeePass 샘플은 kdbxweb에서 가져왔으며 [MIT 라이선스](../../test/fixtures/kdbx/LICENSE)를 따릅니다.

Dart 및 Flutter 패키지에는 각자의 라이선스가 적용됩니다. 앱의 설정 → 정보 → 오픈 소스 라이선스에서 모두 볼 수 있습니다.
