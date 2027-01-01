<div align="center">

<img src="assets/icon/app_icon.png" width="112" alt="Keystow icon">

# Keystow

**An offline password manager. Your vault stays on your own devices, encrypted.**

English · [简体中文](README.zh-CN.md) · [繁體中文](docs/readme/README.zh-Hant.md) · [日本語](docs/readme/README.ja.md) · [한국어](docs/readme/README.ko.md) · [Deutsch](docs/readme/README.de.md) · [Français](docs/readme/README.fr.md) · [Español](docs/readme/README.es.md) · [Italiano](docs/readme/README.it.md) · [Português (Brasil)](docs/readme/README.pt-BR.md) · [Türkçe](docs/readme/README.tr.md) · [Русский](docs/readme/README.ru.md) · [Tiếng Việt](docs/readme/README.vi.md) · [العربية](docs/readme/README.ar.md)

[App Store (iPhone)](https://apps.apple.com/app/id6848472509) ·
[Privacy policy](https://senjanson.github.io/keystow-support/privacy.html) ·
[Feedback](https://github.com/senjanson/keystow-support/issues) ·
[Security](SECURITY.md)

</div>

<img src="docs/screenshots/en/desktop-vault.webp" alt="Keystow on a desktop: item list on the left, a login with its verification code on the right">

## About

Keystow stores logins, bank cards, identities and secure notes in an encrypted database on your device. There is no account to create and no Keystow server. If you use several devices, they sync directly with each other over your local network. If you want an off-site copy, Keystow can write encrypted backups to your own iCloud Drive or Google Drive.

It is written in Flutter, with native code for autofill, the macOS quick panel and local network discovery.

## Contents

- [Features](#features)
- [Platforms](#platforms)
- [Screenshots](#screenshots)
- [Security design](#security-design)
- [Building from source](#building-from-source)
- [Running the tests](#running-the-tests)
- [Project layout](#project-layout)
- [Privacy and feedback](#privacy-and-feedback)
- [License](#license)
- [Third-party material and trademarks](#third-party-material-and-trademarks)

## Features

**Vault**

- Logins, cards, identities and secure notes, with categories, favorites, notes and custom fields
- Two-factor (TOTP) codes next to the login; add one by scanning a QR code, picking an image or typing the secret
- Password history for each login, and a trash that empties itself after 30 days
- Health report that finds weak and reused passwords, computed on the device
- Every item gets its own key, with its own shape and color, so it is easy to spot in the list

**Generator**

- Random passwords (4–64 characters), passphrases (3–8 words) and PINs (4–12 digits)

**Autofill**

- iOS credential provider extension and Android autofill service, both with their own unlock screen
- Verification codes can be filled on iOS 18 and later, or copied when a password is filled

**Sync between your devices**

- Vault sync over the local network, with no server in between
- Pair by scanning a QR code, or by comparing a 6-digit number between two computers
- When the same item was changed on two devices, both versions are kept and you choose
- The first merge can be undone for 7 days
- Optional clipboard sync, set per device

**Backup, import and export**

- Automatic encrypted backups to a folder you choose, plus iCloud Drive or Google Drive on phones
- Import from Bitwarden (CSV, JSON and password-protected JSON), 1Password (CSV and 1PUX), KeePass and KeePassXC (KDBX, XML and CSV), LastPass, Dashlane, Enpass, Chrome, Edge, Firefox and Safari
- Export to an encrypted backup, or to plaintext CSV or JSON after a warning

**Everywhere**

- 14 languages: Arabic, Chinese (Simplified and Traditional), English, French, German, Italian, Japanese, Korean, Portuguese, Russian, Spanish, Turkish and Vietnamese
- Light and dark themes, and a two-page layout for iPhone Duo and desktop windows

## Platforms

| Platform | Status | Autofill | Biometric unlock | Cloud backup | Local network sync |
|---|---|---|---|---|---|
| iPhone (iOS 15.5+) | Released on the [App Store](https://apps.apple.com/app/id6848472509) | Yes | Face ID, Touch ID | iCloud Drive, Google Drive | Yes |
| Android 10+ | Works; not in any store yet | Yes | Yes | Google Drive | Yes |
| macOS 12+ | Works; not released yet | No | Touch ID | No | Yes |
| Windows | In development | No | No | No | Yes |
| Linux | In development | No | No | No | Yes |

- macOS also has a menu bar quick panel with a global shortcut, and locks when the Mac sleeps.
- Windows and Linux builds are checked by automated UI tests on GitHub Actions. They do not have a tray icon, a global shortcut or an installer yet. Pairing between two apps on the same system has been tested there; syncing with a real phone or Mac has not.
- On Linux, the app does not start without libsecret. Install it first: `sudo apt install libsecret-1-0` on Debian and Ubuntu, `sudo dnf install libsecret` on Fedora, `sudo pacman -S libsecret` on Arch.
- On Linux, sync needs a system keyring (GNOME Keyring or KWallet) and Avahi for discovery.

## Screenshots

The screenshots are rendered from the app's own interface code, filled with made-up data.

### Phone

| Vault | Item | Edit | Generator | Health report |
|:---:|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/en/phone-vault.webp" width="180" alt="Vault list"> | <img src="docs/screenshots/en/phone-detail.webp" width="180" alt="Login details with a verification code"> | <img src="docs/screenshots/en/phone-edit.webp" width="180" alt="Editing a login"> | <img src="docs/screenshots/en/phone-generator.webp" width="180" alt="Password generator"> | <img src="docs/screenshots/en/phone-health.webp" width="180" alt="Password health report"> |
| **Settings** | **Devices & sync** | **Backup** | **Lock screen** | **Dark theme** |
| <img src="docs/screenshots/en/phone-settings.webp" width="180" alt="Settings"> | <img src="docs/screenshots/en/phone-sync.webp" width="180" alt="Paired devices"> | <img src="docs/screenshots/en/phone-backup.webp" width="180" alt="Backup settings"> | <img src="docs/screenshots/en/phone-lock.webp" width="180" alt="Lock screen"> | <img src="docs/screenshots/en/phone-dark.webp" width="180" alt="Vault in the dark theme"> |

### Desktop

| | |
|:---:|:---:|
| <img src="docs/screenshots/en/desktop-lock.webp" alt="Lock screen"><br>Lock screen | <img src="docs/screenshots/en/desktop-edit.webp" alt="Editing a login"><br>Edit |
| <img src="docs/screenshots/en/desktop-generator.webp" alt="Password generator"><br>Generator | <img src="docs/screenshots/en/desktop-health.webp" alt="Password health report"><br>Health report |
| <img src="docs/screenshots/en/desktop-sync.webp" alt="Paired devices"><br>Devices & sync | <img src="docs/screenshots/en/desktop-settings.webp" alt="Settings"><br>Settings |
| <img src="docs/screenshots/en/desktop-backup.webp" alt="Backup settings"><br>Backup | <img src="docs/screenshots/en/desktop-restore.webp" alt="Restoring from a backup"><br>Restore from backup |
| <img src="docs/screenshots/en/desktop-dark.webp" alt="Vault in the dark theme"><br>Dark theme | |

## Security design

Keystow has not been audited by a third party. This section describes what the code does today; reviews are welcome.

### Master password and keys

- The master password is never stored and never sent anywhere. If you forget it, nobody can recover the vault.
- PBKDF2-HMAC-SHA256 with 600,000 iterations and a random 16-byte salt turns the master password into a master key. HKDF-SHA256 then derives two separate 256-bit keys: one for the database and one for item contents. See [`key_derivation.dart`](lib/core/crypto/key_derivation.dart).
- After 5 wrong attempts in a row, the app makes you wait before each new one: 30 seconds, then 1, 5 and 15 minutes. The iOS autofill extension shares the same counter.

### Data at rest

- The whole database is encrypted with [SQLCipher](https://www.zetetic.net/sqlcipher/). The app refuses to create a vault if the SQLite library it loaded is not SQLCipher, and an encrypted vault cannot be opened without it.
- Item contents (passwords, verification code secrets, card numbers, notes and so on) are encrypted a second time with AES-256-GCM and a random nonce for each write. Titles, the subtitle shown in the list (such as the username) and category names have the SQLCipher layer only. See [`field_encryptor.dart`](lib/core/crypto/field_encryptor.dart).
- Two things are stored outside the encrypted database: custom icon images, as ordinary files in the app's private folder; and, if you turn on iOS autofill, the website and username of each login, which iOS keeps so it can show suggestions above the keyboard. Neither contains passwords.
- With biometric unlock on, the unlock keys are kept in the system's secure storage (Keychain or Keystore). It is off until you turn it on.

### While the app is open

- The vault locks when you leave the app or stop using it, after 30 seconds by default. The time can be changed, or turned off. Keys are wiped from memory on lock, as far as Dart allows.
- A copied password is cleared from the clipboard after 30 seconds, and is marked as sensitive so that clipboard history and cloud clipboards skip it where the system supports that.
- Android blocks screenshots by default. iOS hides the content in the app switcher.

### Local network sync

- Every connection uses the [Noise protocol](https://noiseprotocol.org/) with Curve25519, ChaCha20-Poly1305 and SHA-256. The implementation is in [`noise.dart`](lib/features/sync/transport/noise.dart) and is tested against published test vectors.
- Pairing by QR code uses the `XKpsk3` handshake; the code carries the other device's public key and a one-time secret. Two computers use `XX`, and you compare a 6-digit number on both screens.
- Later connections use `IK`: each side already knows the other's public key, and unpaired devices are refused.
- Devices sync only while both vaults are unlocked. On a computer, clipboard sync keeps running when only the vault is locked, and stops while the system's lock screen is on.

### Backups

- A `.pvbak` file is a ZIP that holds the key derivation salt and one AES-256-GCM payload with your items, categories and custom icons. It is encrypted before it leaves the app, and opens with the master password you had when it was made.
- Automatic backups keep the 3 newest files, plus one for each of the last 7 days that have a backup.
- Google sign-in is only used when you back up to Google Drive or restore from it.

To report a vulnerability, please follow [SECURITY.md](SECURITY.md) and do not open a public issue.

## Building from source

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.44.9, the only version this project is tested with. With [fvm](https://fvm.app/), run `fvm use 3.44.9` and put `fvm` in front of the commands below.

```bash
flutter pub get
```

### iOS and macOS

You need Xcode and CocoaPods. Plugins are linked through CocoaPods, so turn off Swift Package Manager for these builds:

```bash
export FLUTTER_SWIFT_PACKAGE_MANAGER=false
flutter build ios --simulator --debug
```

The simulator build needs no signing. For macOS and for a real iPhone you need your own Apple Developer team:

1. Copy `Signing.example.xcconfig` to `Signing.local.xcconfig` and fill in your Team ID. Git ignores this file.
2. Replace the bundle ID with your own: `com.asen.password` on iOS and Android, and the one in `macos/Runner/Configs/AppInfo.xcconfig` on macOS. On iOS, also replace the App Group and the iCloud container. The App Group is what lets the autofill extension read the vault.
3. For Google Drive backup, create your own OAuth client and replace `GIDClientID` and the matching URL scheme in `ios/Runner/Info.plist`.

Then build for macOS:

```bash
flutter build macos --debug
```

The debug build is called “Keystow Dev” and keeps its data apart from the released app.

### Android

```bash
flutter build apk --release
```

Without `android/key.properties`, release builds are signed with the debug key. Google Drive backup needs an OAuth client registered for your package name and signing certificate. Set `KEYSTOW_DEV=1` to build a copy with the ID `com.asen.password.dev`, which can be installed next to the normal one.

### Windows

You need Visual Studio with the “Desktop development with C++” workload.

```bash
flutter build windows --release
```

### Linux

```bash
sudo apt-get install clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev libsecret-1-dev libssl-dev libstdc++-12-dev
flutter build linux --release
```

A build only runs on systems with the same or a newer glibc. CI builds on Ubuntu 22.04 for that reason.

## Running the tests

```bash
flutter analyze lib test integration_test tool/ui_test
flutter test
```

The full run has more than 2,000 tests and takes several minutes. On Linux, install `libsqlite3-dev` first.

`integration_test/` runs on a device or simulator and checks, among other things, that the database is really encrypted. **It erases the vault of the app it runs in**, so only use it with a test install. `tool/ui_test/` drives the desktop app with real mouse and keyboard input; the workflows in `.github/workflows/` show how it is started.

## Project layout

```text
lib/
  core/        encryption, database, locking, theme, routing, desktop shell
  features/
    auth/        first setup, unlock
    vault/       items, trash, health report, search
    categories/  categories
    generator/   passwords, passphrases, PINs
    sync/        pairing, encrypted channel, merging, clipboard
    settings/    settings, backup, import and export
  l10n/        text in 14 languages
packages/
  lan_discovery/  finds devices on the local network
ios/AutofillExtension/  iOS autofill extension (Swift)
android/app/src/main/kotlin/…/autofill/  Android autofill service (Kotlin)
macos/Runner/  menu bar, quick panel, global shortcut (Swift)
test/          unit and widget tests; keys and passwords in test/fixtures are public test data
integration_test/  tests that run on a device
tool/          scripts for icons, fonts, translations and desktop UI tests
```

Code comments are written in Chinese.

## Privacy and feedback

- [Privacy policy](https://senjanson.github.io/keystow-support/privacy.html)
- Questions, bugs and ideas: [keystow-support issues](https://github.com/senjanson/keystow-support/issues). Please leave out real passwords, backup files and personal data.
- Security problems: [SECURITY.md](SECURITY.md)

## License

Keystow is released under the [GNU General Public License v3.0](LICENSE). You may use, study, change and share it; if you distribute a changed version, you must publish its source code under the same license. The material listed below has its own terms and is not covered by this license.

## Third-party material and trademarks

**Brand icons.** `assets/icons/brands/` holds the logos of websites and apps, used only so that you can recognize your own items. These names and logos are trademarks of their owners. They are not covered by the GPL, and Keystow is not affiliated with, endorsed by or sponsored by any of these companies. If you own one of these marks and want it removed or changed, please [open an issue](https://github.com/senjanson/keystow-support/issues) and it will be taken care of.

**Fonts.** Figtree, Geologica, JetBrains Mono, Rubik and Noto Sans SC, TC, JP and KR, under the SIL Open Font License 1.1. Some files are subsets and are renamed. The license texts are in [`assets/fonts/licenses/`](assets/fonts/licenses/).

**Word list.** The passphrase generator uses the [EFF Large Wordlist](https://www.eff.org/dice), © Electronic Frontier Foundation, under [CC BY 3.0 US](https://creativecommons.org/licenses/by/3.0/us/). Four hyphenated words were removed.

**SQLCipher.** © Zetetic LLC, under a BSD-style license.

**Test data.** The KeePass samples in `test/fixtures/kdbx/` come from kdbxweb, under the [MIT license](test/fixtures/kdbx/LICENSE).

Dart and Flutter packages keep their own licenses. The app lists them all under Settings → About → Open-source licenses.
