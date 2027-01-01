<div align="center">

<img src="../../assets/icon/app_icon.png" width="112" alt="Keystow">

# Keystow

**Ein Passwortmanager, der offline arbeitet. Dein Tresor bleibt verschlüsselt auf deinen eigenen Geräten.**

[English](../../README.md) · [简体中文](../../README.zh-CN.md) · [繁體中文](README.zh-Hant.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · Deutsch · [Français](README.fr.md) · [Español](README.es.md) · [Italiano](README.it.md) · [Português (Brasil)](README.pt-BR.md) · [Türkçe](README.tr.md) · [Русский](README.ru.md) · [Tiếng Việt](README.vi.md) · [العربية](README.ar.md)

*Dies ist eine Übersetzung. Bei Abweichungen gilt die [englische Fassung](../../README.md).*

[App Store (iPhone)](https://apps.apple.com/app/id6848472509) ·
[Datenschutzerklärung](https://senjanson.github.io/keystow-support/privacy.html) ·
[Feedback](https://github.com/senjanson/keystow-support/issues) ·
[Sicherheit](../../SECURITY.md)

</div>

<img src="../../docs/screenshots/de/desktop-vault.webp" alt="Keystow auf dem Desktop: links die Liste der Einträge, rechts ein Login mit Bestätigungscode">

## Über Keystow

Keystow speichert Logins, Karten, Identitäten und sichere Notizen in einer verschlüsselten Datenbank auf deinem Gerät. Du brauchst kein Konto, und es gibt keinen Keystow-Server. Wenn du mehrere Geräte verwendest, synchronisieren sie sich direkt miteinander über dein lokales Netzwerk. Wenn du eine Kopie an einem anderen Ort möchtest, kann Keystow verschlüsselte Backups in deinem eigenen iCloud Drive oder Google Drive ablegen.

Die App ist in Flutter geschrieben. Das automatische Ausfüllen, das Schnellfenster unter macOS und die Gerätesuche im lokalen Netzwerk verwenden nativen Code.

## Inhalt

- [Über Keystow](#über-keystow)
- [Funktionen](#funktionen)
- [Plattformen](#plattformen)
- [Bildschirmfotos](#bildschirmfotos)
- [Sicherheitskonzept](#sicherheitskonzept)
- [Aus dem Quellcode bauen](#aus-dem-quellcode-bauen)
- [Tests ausführen](#tests-ausführen)
- [Projektstruktur](#projektstruktur)
- [Datenschutz und Feedback](#datenschutz-und-feedback)
- [Lizenz](#lizenz)
- [Material Dritter und Marken](#material-dritter-und-marken)

## Funktionen

**Tresor**

- Logins, Karten, Identitäten und sichere Notizen, mit Kategorien, Favoriten, Notizen und eigenen Feldern
- Codes für die Zwei-Faktor-Authentifizierung (TOTP) direkt beim Login; hinzufügen per QR-Code, aus einem Bild oder durch Eingabe des Schlüssels
- Passwortverlauf für jeden Login und ein Papierkorb, der sich nach 30 Tagen selbst leert
- Sicherheitsbericht, der schwache und mehrfach verwendete Passwörter findet; berechnet wird er auf dem Gerät
- Jeder Eintrag bekommt einen eigenen Schlüssel mit eigener Form und Farbe, damit du ihn in der Liste schnell erkennst

**Generator**

- Zufällige Passwörter (4–64 Zeichen), Passphrasen (3–8 Wörter) und PINs (4–12 Ziffern)

**Automatisch ausfüllen**

- Credential-Provider-Erweiterung für iOS und Autofill-Dienst für Android, beide mit eigenem Entsperrbildschirm
- Bestätigungscodes lassen sich ab iOS 18 automatisch ausfüllen oder beim Ausfüllen eines Passworts kopieren

**Synchronisierung zwischen deinen Geräten**

- Der Tresor wird über das lokale Netzwerk synchronisiert, ohne Server dazwischen
- Koppeln per QR-Code oder, zwischen zwei Computern, durch Vergleich einer 6-stelligen Zahl
- Wurde derselbe Eintrag auf zwei Geräten geändert, bleiben beide Versionen erhalten und du entscheidest
- Das erste Zusammenführen lässt sich 7 Tage lang widerrufen
- Auf Wunsch wird auch die Zwischenablage synchronisiert, einstellbar für jedes Gerät

**Backup, Import und Export**

- Automatische verschlüsselte Backups in einen Ordner deiner Wahl, auf dem Handy zusätzlich in iCloud Drive oder Google Drive
- Import aus Bitwarden (CSV, JSON und passwortgeschütztes JSON), 1Password (CSV und 1PUX), KeePass und KeePassXC (KDBX, XML und CSV), LastPass, Dashlane, Enpass, Chrome, Edge, Firefox und Safari
- Export als verschlüsseltes Backup oder, nach einer Warnung, im Klartext als CSV oder JSON

**Überall**

- 14 Sprachen: Arabisch, Chinesisch (vereinfacht und traditionell), Deutsch, Englisch, Französisch, Italienisch, Japanisch, Koreanisch, Portugiesisch, Russisch, Spanisch, Türkisch und Vietnamesisch
- Helles und dunkles Erscheinungsbild sowie ein zweiseitiges Layout für iPhone Duo und Desktop-Fenster

## Plattformen

| Plattform | Stand | Automatisch ausfüllen | Biometrisches Entsperren | Cloud-Backup | Synchronisierung im lokalen Netzwerk |
|---|---|---|---|---|---|
| iPhone (iOS 15.5+) | Im [App Store](https://apps.apple.com/app/id6848472509) erhältlich | Ja | Face ID, Touch ID | iCloud Drive, Google Drive | Ja |
| Android 10+ | Funktioniert; noch in keinem Store | Ja | Ja | Google Drive | Ja |
| macOS 12+ | Funktioniert; noch nicht veröffentlicht | Nein | Touch ID | Nein | Ja |
| Windows | In Entwicklung | Nein | Nicht geprüft | Nein | Ja |
| Linux | In Entwicklung | Nein | Nein | Nein | Ja |

- Unter macOS gibt es außerdem ein Schnellfenster in der Menüleiste mit globalem Tastaturkurzbefehl; der Tresor wird gesperrt, wenn der Mac in den Ruhezustand geht.
- Die Versionen für Windows und Linux werden mit automatischen UI-Tests auf GitHub Actions geprüft. Ein Symbol im Infobereich, ein globaler Tastaturkurzbefehl und ein Installationsprogramm fehlen noch. Das Koppeln zweier Apps auf demselben System ist dort getestet, die Synchronisierung mit einem echten Handy oder Mac noch nicht.
- Unter Linux startet die App nicht ohne libsecret. Installiere es zuerst: `sudo apt install libsecret-1-0` unter Debian und Ubuntu, `sudo dnf install libsecret` unter Fedora, `sudo pacman -S libsecret` unter Arch.
- Unter Linux braucht die Synchronisierung einen System-Schlüsselbund (GNOME Keyring oder KWallet) und Avahi für die Gerätesuche.

## Bildschirmfotos

Die Bilder sind mit dem Oberflächencode der App selbst gerendert und mit erfundenen Daten gefüllt.

### Handy

| Tresor | Eintrag | Bearbeiten | Generator | Sicherheitsbericht |
|:---:|:---:|:---:|:---:|:---:|
| <img src="../../docs/screenshots/de/phone-vault.webp" width="180" alt="Tresor"> | <img src="../../docs/screenshots/de/phone-detail.webp" width="180" alt="Eintrag"> | <img src="../../docs/screenshots/de/phone-edit.webp" width="180" alt="Bearbeiten"> | <img src="../../docs/screenshots/de/phone-generator.webp" width="180" alt="Generator"> | <img src="../../docs/screenshots/de/phone-health.webp" width="180" alt="Sicherheitsbericht"> |
| **Einstellungen** | **Geräte & Synchronisierung** | **Backup** | **Sperrbildschirm** | **Dunkles Erscheinungsbild** |
| <img src="../../docs/screenshots/de/phone-settings.webp" width="180" alt="Einstellungen"> | <img src="../../docs/screenshots/de/phone-sync.webp" width="180" alt="Geräte & Synchronisierung"> | <img src="../../docs/screenshots/de/phone-backup.webp" width="180" alt="Backup"> | <img src="../../docs/screenshots/de/phone-lock.webp" width="180" alt="Sperrbildschirm"> | <img src="../../docs/screenshots/de/phone-dark.webp" width="180" alt="Dunkles Erscheinungsbild"> |

### Desktop

| | |
|:---:|:---:|
| <img src="../../docs/screenshots/de/desktop-lock.webp" alt="Sperrbildschirm"><br>Sperrbildschirm | <img src="../../docs/screenshots/de/desktop-edit.webp" alt="Bearbeiten"><br>Bearbeiten |
| <img src="../../docs/screenshots/de/desktop-generator.webp" alt="Generator"><br>Generator | <img src="../../docs/screenshots/de/desktop-health.webp" alt="Sicherheitsbericht"><br>Sicherheitsbericht |
| <img src="../../docs/screenshots/de/desktop-sync.webp" alt="Geräte & Synchronisierung"><br>Geräte & Synchronisierung | <img src="../../docs/screenshots/de/desktop-settings.webp" alt="Einstellungen"><br>Einstellungen |
| <img src="../../docs/screenshots/de/desktop-backup.webp" alt="Backup"><br>Backup | <img src="../../docs/screenshots/de/desktop-restore.webp" alt="Aus Backup wiederherstellen"><br>Aus Backup wiederherstellen |
| <img src="../../docs/screenshots/de/desktop-dark.webp" alt="Dunkles Erscheinungsbild"><br>Dunkles Erscheinungsbild | |

## Sicherheitskonzept

Keystow wurde nicht von Dritten geprüft. Dieser Abschnitt beschreibt, was der Code heute tut; Prüfungen sind willkommen.

### Master-Passwort und Schlüssel

- Das Master-Passwort wird nie gespeichert und nie irgendwohin gesendet. Wenn du es vergisst, kann niemand den Tresor wiederherstellen.
- PBKDF2-HMAC-SHA256 mit 600.000 Iterationen und einem zufälligen 16-Byte-Salt macht aus dem Master-Passwort einen Hauptschlüssel. Daraus leitet HKDF-SHA256 zwei getrennte 256-Bit-Schlüssel ab: einen für die Datenbank und einen für die Inhalte der Einträge. Siehe [`key_derivation.dart`](../../lib/core/crypto/key_derivation.dart).
- Nach 5 falschen Eingaben in Folge musst du vor jedem weiteren Versuch warten: zuerst 30 Sekunden, dann 1, 5 und 15 Minuten. Die iOS-Erweiterung zum automatischen Ausfüllen verwendet denselben Zähler.

### Gespeicherte Daten

- Die gesamte Datenbank ist mit [SQLCipher](https://www.zetetic.net/sqlcipher/) verschlüsselt. Die App weigert sich, einen Tresor anzulegen, wenn die geladene SQLite-Bibliothek nicht SQLCipher ist, und ein verschlüsselter Tresor lässt sich ohne SQLCipher nicht öffnen.
- Die Inhalte der Einträge (Passwörter, Schlüssel für Bestätigungscodes, Kartennummern, Notizen usw.) werden ein zweites Mal mit AES-256-GCM verschlüsselt, mit einer neuen zufälligen Nonce bei jedem Schreibvorgang. Für Titel, den in der Liste gezeigten Untertitel (etwa den Benutzernamen) und Kategorienamen gibt es nur die SQLCipher-Ebene. Siehe [`field_encryptor.dart`](../../lib/core/crypto/field_encryptor.dart).
- Zwei Dinge liegen außerhalb der verschlüsselten Datenbank: Bilder für eigene Symbole, als gewöhnliche Dateien im privaten Ordner der App; und, wenn du das automatische Ausfüllen unter iOS einschaltest, Website und Benutzername jedes Logins, die iOS aufbewahrt, um über der Tastatur Vorschläge zu zeigen. Beides enthält keine Passwörter.
- Bei eingeschaltetem biometrischen Entsperren liegen die Schlüssel zum Entsperren im sicheren Speicher des Systems (Keychain oder Keystore). Die Funktion ist aus, bis du sie einschaltest.

### Während die App geöffnet ist

- Der Tresor wird gesperrt, wenn du die App verlässt oder nicht mehr benutzt, standardmäßig nach 30 Sekunden. Du kannst die Zeit ändern oder die Sperre abschalten. Beim Sperren werden die Schlüssel aus dem Speicher gelöscht, soweit Dart das zulässt.
- Ein kopiertes Passwort wird nach 30 Sekunden aus der Zwischenablage gelöscht. Es ist als vertraulich markiert, sodass Zwischenablageverläufe und Cloud-Zwischenablagen es auslassen, sofern das System das unterstützt.
- Android blockiert Bildschirmfotos standardmäßig. iOS verbirgt den Inhalt im App-Umschalter.

### Synchronisierung im lokalen Netzwerk

- Jede Verbindung verwendet das [Noise-Protokoll](https://noiseprotocol.org/) mit Curve25519, ChaCha20-Poly1305 und SHA-256. Die Implementierung steht in [`noise.dart`](../../lib/features/sync/transport/noise.dart) und wird mit veröffentlichten Testvektoren geprüft.
- Das Koppeln per QR-Code verwendet den Handshake `XKpsk3`; der Code enthält den öffentlichen Schlüssel des anderen Geräts und ein einmaliges Geheimnis. Zwei Computer verwenden `XX`, und du vergleichst eine 6-stellige Zahl auf beiden Bildschirmen.
- Spätere Verbindungen verwenden `IK`: Beide Seiten kennen den öffentlichen Schlüssel der anderen bereits, und nicht gekoppelte Geräte werden abgewiesen.
- Geräte synchronisieren sich nur, solange beide Tresore entsperrt sind. Auf einem Computer läuft die Synchronisierung der Zwischenablage weiter, wenn nur der Tresor gesperrt ist; sie pausiert, solange der Sperrbildschirm des Systems aktiv ist.

### Backups

- Eine `.pvbak`-Datei ist ein ZIP mit dem Salt für die Schlüsselableitung und einem mit AES-256-GCM verschlüsselten Datenblock, der deine Einträge, Kategorien und eigenen Symbole enthält. Sie wird verschlüsselt, bevor sie die App verlässt, und lässt sich mit dem Master-Passwort öffnen, das du beim Erstellen hattest.
- Automatische Backups behalten die 3 neuesten Dateien und dazu je eine für die letzten 7 Tage, an denen es ein Backup gibt.
- Die Anmeldung bei Google wird nur verwendet, wenn du in Google Drive sicherst oder daraus wiederherstellst.

Wenn du eine Sicherheitslücke melden möchtest, folge bitte [SECURITY.md](../../SECURITY.md) und eröffne kein öffentliches Issue.

## Aus dem Quellcode bauen

Du brauchst [Flutter](https://docs.flutter.dev/get-started/install) 3.44.9, die einzige Version, mit der dieses Projekt getestet ist. Mit [fvm](https://fvm.app/) führst du `fvm use 3.44.9` aus und stellst den folgenden Befehlen `fvm` voran.

```bash
flutter pub get
```

### iOS und macOS

Du brauchst Xcode und CocoaPods. Plugins werden über CocoaPods eingebunden, schalte deshalb den Swift Package Manager für diese Builds aus:

```bash
export FLUTTER_SWIFT_PACKAGE_MANAGER=false
flutter build ios --simulator --debug
```

Der Build für den Simulator braucht keine Signatur. Für macOS und ein echtes iPhone brauchst du ein eigenes Apple-Developer-Team:

1. Kopiere `Signing.example.xcconfig` nach `Signing.local.xcconfig` und trage deine Team-ID ein. Git ignoriert diese Datei.
2. Ersetze die Bundle-ID durch deine eigene: `com.asen.password` unter iOS und Android, unter macOS die in `macos/Runner/Configs/AppInfo.xcconfig`. Unter iOS musst du auch die App Group und den iCloud-Container ersetzen. Über die App Group liest die Erweiterung zum automatischen Ausfüllen den Tresor.
3. Für das Google Drive-Backup legst du einen eigenen OAuth-Client an und ersetzt `GIDClientID` und das zugehörige URL-Schema in `ios/Runner/Info.plist`.

Danach baust du für macOS:

```bash
flutter build macos --debug
```

Der Debug-Build heißt „Keystow Dev“ und hält seine Daten getrennt von der veröffentlichten App.

### Android

```bash
flutter build apk --release
```

Ohne `android/key.properties` werden Release-Builds mit dem Debug-Schlüssel signiert. Das Google Drive-Backup braucht einen OAuth-Client, der für deinen Paketnamen und dein Signaturzertifikat registriert ist. Mit `KEYSTOW_DEV=1` baust du eine Kopie mit der ID `com.asen.password.dev`, die sich neben der normalen App installieren lässt.

### Windows

Du brauchst Visual Studio mit dem Workload „Desktopentwicklung mit C++“.

```bash
flutter build windows --release
```

### Linux

```bash
sudo apt-get install clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev libsecret-1-dev libssl-dev libstdc++-12-dev
flutter build linux --release
```

Ein Build läuft nur auf Systemen mit derselben oder einer neueren glibc. Deshalb baut die CI unter Ubuntu 22.04.

## Tests ausführen

```bash
flutter analyze lib test integration_test tool/ui_test
flutter test
```

Der vollständige Durchlauf umfasst mehr als 2.000 Tests und dauert einige Minuten. Installiere unter Linux zuerst `libsqlite3-dev`.

`integration_test/` läuft auf einem Gerät oder Simulator und prüft unter anderem, ob die Datenbank wirklich verschlüsselt ist. **Dabei wird der Tresor der App gelöscht, in der die Tests laufen**; verwende sie also nur mit einer Testinstallation. `tool/ui_test/` bedient die Desktop-App mit echten Maus- und Tastatureingaben; wie das gestartet wird, zeigen die Workflows in `.github/workflows/`.

## Projektstruktur

```text
lib/
  core/        Verschlüsselung, Datenbank, Sperre, Design, Routing, Desktop-Rahmen
  features/
    auth/        Ersteinrichtung, Entsperren
    vault/       Einträge, Papierkorb, Sicherheitsbericht, Suche
    categories/  Kategorien
    generator/   Passwörter, Passphrasen, PINs
    sync/        Koppeln, verschlüsselter Kanal, Zusammenführen, Zwischenablage
    settings/    Einstellungen, Backup, Import und Export
  l10n/        Texte in 14 Sprachen
packages/
  lan_discovery/  findet Geräte im lokalen Netzwerk
ios/AutofillExtension/  iOS-Erweiterung zum automatischen Ausfüllen (Swift)
android/app/src/main/kotlin/…/autofill/  Android-Dienst zum automatischen Ausfüllen (Kotlin)
macos/Runner/  Menüleiste, Schnellfenster, globaler Tastaturkurzbefehl (Swift)
test/          Unit- und Widget-Tests; Schlüssel und Passwörter in test/fixtures sind öffentliche Testdaten
integration_test/  Tests, die auf einem Gerät laufen
tool/          Skripte für Symbole, Schriften, Übersetzungen und Desktop-UI-Tests
```

Die Kommentare im Code sind auf Chinesisch.

## Datenschutz und Feedback

- [Datenschutzerklärung](https://senjanson.github.io/keystow-support/privacy.html)
- Fragen, Fehler und Ideen: [keystow-support-Issues](https://github.com/senjanson/keystow-support/issues). Bitte gib keine echten Passwörter, Backup-Dateien oder persönlichen Daten an.
- Sicherheitsprobleme: [SECURITY.md](../../SECURITY.md)

## Lizenz

Keystow steht unter der [GNU General Public License v3.0](../../LICENSE). Du darfst es verwenden, untersuchen, ändern und weitergeben; wenn du eine geänderte Version verbreitest, musst du ihren Quellcode unter derselben Lizenz veröffentlichen. Für das unten genannte Material gelten eigene Bedingungen, es fällt nicht unter diese Lizenz.

## Material Dritter und Marken

**Markensymbole.** `assets/icons/brands/` enthält Logos von Websites und Apps, die nur dazu dienen, dass du deine eigenen Einträge erkennst. Diese Namen und Logos sind Marken ihrer Inhaber. Sie fallen nicht unter die GPL, und Keystow ist mit keinem dieser Unternehmen verbunden und wird von keinem unterstützt oder gesponsert. Wenn dir eine dieser Marken gehört und du sie entfernen oder ändern lassen möchtest, [eröffne bitte ein Issue](https://github.com/senjanson/keystow-support/issues); wir kümmern uns darum.

**Schriften.** Figtree, Geologica, JetBrains Mono, Rubik und Noto Sans SC, TC, JP und KR, unter der SIL Open Font License 1.1. Einige Dateien sind Teilmengen und umbenannt. Die Lizenztexte liegen in [`assets/fonts/licenses/`](../../assets/fonts/licenses/).

**Wortliste.** Der Passphrasen-Generator verwendet die [EFF Large Wordlist](https://www.eff.org/dice), © Electronic Frontier Foundation, unter [CC BY 3.0 US](https://creativecommons.org/licenses/by/3.0/us/). Vier Wörter mit Bindestrich wurden entfernt.

**SQLCipher.** © Zetetic LLC, unter einer Lizenz im BSD-Stil.

**Testdaten.** Die KeePass-Beispiele in `test/fixtures/kdbx/` stammen aus kdbxweb und stehen unter der [MIT-Lizenz](../../test/fixtures/kdbx/LICENSE).

Dart- und Flutter-Pakete behalten ihre eigenen Lizenzen. Die App listet sie alle unter Einstellungen → Info → Open-Source-Lizenzen auf.
