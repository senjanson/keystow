<div align="center">

<img src="../../assets/icon/app_icon.png" width="112" alt="Keystow">

# Keystow

**Un gestore di password offline. La tua cassaforte resta sui tuoi dispositivi, crittografata.**

[English](../../README.md) · [简体中文](../../README.zh-CN.md) · [繁體中文](README.zh-Hant.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · Italiano · [Português (Brasil)](README.pt-BR.md) · [Türkçe](README.tr.md) · [Русский](README.ru.md) · [Tiếng Việt](README.vi.md) · [العربية](README.ar.md)

*Questo documento è una traduzione. In caso di differenze fa fede la [versione inglese](../../README.md).*

[App Store (iPhone)](https://apps.apple.com/app/id6848472509) ·
[Informativa sulla privacy](https://senjanson.github.io/keystow-support/privacy.html) ·
[Feedback](https://github.com/senjanson/keystow-support/issues) ·
[Sicurezza](../../SECURITY.md)

</div>

<img src="../../docs/screenshots/it/desktop-vault.webp" alt="Keystow su un computer: a sinistra l’elenco degli elementi, a destra un login con il suo codice di verifica">

## Che cos’è

Keystow conserva login, carte, identità e note sicure in un database crittografato sul tuo dispositivo. Non devi creare un account e non esiste un server Keystow. Se usi più dispositivi, si sincronizzano direttamente tra loro sulla rete locale. Se vuoi una copia altrove, Keystow può salvare backup crittografati nel tuo iCloud Drive o Google Drive.

È scritta in Flutter, con codice nativo per l’inserimento automatico, la finestra rapida di macOS e la ricerca dei dispositivi nella rete locale.

## Indice

- [Che cos’è](#che-cosè)
- [Funzioni](#funzioni)
- [Piattaforme](#piattaforme)
- [Istantanee dello schermo](#istantanee-dello-schermo)
- [Progettazione della sicurezza](#progettazione-della-sicurezza)
- [Compilare dal codice sorgente](#compilare-dal-codice-sorgente)
- [Eseguire i test](#eseguire-i-test)
- [Struttura del progetto](#struttura-del-progetto)
- [Privacy e feedback](#privacy-e-feedback)
- [Licenza](#licenza)
- [Materiale di terzi e marchi](#materiale-di-terzi-e-marchi)

## Funzioni

**Cassaforte**

- Login, carte, identità e note sicure, con categorie, preferiti, note e campi personalizzati
- Codici per l’autenticazione a due fattori (TOTP) accanto al login; si aggiungono scansionando un codice QR, scegliendo un’immagine o inserendo la chiave
- Cronologia password per ogni login e un cestino che si svuota da solo dopo 30 giorni
- Rapporto sulla salute che trova le password deboli e riutilizzate, calcolato sul dispositivo
- Ogni elemento ha la sua chiave, con forma e colore propri, così lo riconosci subito nell’elenco

**Generatore**

- Password casuali (4–64 caratteri), passphrase (3–8 parole) e PIN (4–12 cifre)

**Inserimento automatico**

- Estensione per la fornitura di credenziali su iOS e servizio di inserimento automatico su Android, entrambi con la propria schermata di sblocco
- I codici di verifica si possono inserire automaticamente da iOS 18 in poi, oppure copiare quando viene inserita una password

**Sincronizzazione tra i tuoi dispositivi**

- Sincronizzazione della cassaforte sulla rete locale, senza server intermedi
- Abbinamento con un codice QR oppure, tra due computer, confrontando un numero di 6 cifre
- Se lo stesso elemento è stato modificato su due dispositivi, vengono conservate entrambe le versioni e scegli tu
- La prima unione si può annullare entro 7 giorni
- Sincronizzazione facoltativa degli appunti, da impostare su ogni dispositivo

**Backup, importazione ed esportazione**

- Backup crittografati automatici in una cartella a tua scelta e, sul telefono, anche su iCloud Drive o Google Drive
- Importazione da Bitwarden (CSV, JSON e JSON protetto da password), 1Password (CSV e 1PUX), KeePass e KeePassXC (KDBX, XML e CSV), LastPass, Dashlane, Enpass, Chrome, Edge, Firefox e Safari
- Esportazione in un backup crittografato oppure, dopo un avviso, in chiaro come CSV o JSON

**Ovunque**

- 14 lingue: arabo, cinese (semplificato e tradizionale), coreano, francese, giapponese, inglese, italiano, portoghese, russo, spagnolo, tedesco, turco e vietnamita
- Aspetto chiaro e scuro, e un layout a due pagine per iPhone Duo e le finestre desktop

## Piattaforme

| Piattaforma | Stato | Inserimento automatico | Sblocco biometrico | Backup su cloud | Sincronizzazione in rete locale |
|---|---|---|---|---|---|
| iPhone (iOS 15.5+) | Disponibile su [App Store](https://apps.apple.com/app/id6848472509) | Sì | Face ID, Touch ID | iCloud Drive, Google Drive | Sì |
| Android 10+ | Funziona; non ancora in uno store | Sì | Sì | Google Drive | Sì |
| macOS 12+ | Funziona; non ancora pubblicata | No | Touch ID | No | Sì |
| Windows | In sviluppo | No | Non verificato | No | Sì |
| Linux | In sviluppo | No | No | No | Sì |

- Su macOS c’è anche una finestra rapida nella barra dei menu con una scorciatoia globale, e la cassaforte si blocca quando il Mac va in stop.
- Le versioni per Windows e Linux sono controllate da test automatici dell’interfaccia su GitHub Actions. Non hanno ancora un’icona nell’area di notifica, una scorciatoia globale o un programma di installazione. Lì è stato provato l’abbinamento tra due app sullo stesso sistema; la sincronizzazione con un telefono o un Mac reale non ancora.
- Su Linux l’app non si avvia senza libsecret. Installalo prima: `sudo apt install libsecret-1-0` su Debian e Ubuntu, `sudo dnf install libsecret` su Fedora, `sudo pacman -S libsecret` su Arch.
- Su Linux la sincronizzazione richiede un portachiavi di sistema (GNOME Keyring o KWallet) e Avahi per trovare i dispositivi.

## Istantanee dello schermo

Le immagini sono generate dal codice dell’interfaccia dell’app, con dati inventati.

### Telefono

| Cassaforte | Elemento | Modifica | Generatore | Rapporto sulla salute |
|:---:|:---:|:---:|:---:|:---:|
| <img src="../../docs/screenshots/it/phone-vault.webp" width="180" alt="Cassaforte"> | <img src="../../docs/screenshots/it/phone-detail.webp" width="180" alt="Elemento"> | <img src="../../docs/screenshots/it/phone-edit.webp" width="180" alt="Modifica"> | <img src="../../docs/screenshots/it/phone-generator.webp" width="180" alt="Generatore"> | <img src="../../docs/screenshots/it/phone-health.webp" width="180" alt="Rapporto sulla salute"> |
| **Impostazioni** | **Dispositivi e sincronizzazione** | **Backup** | **Schermata di blocco** | **Aspetto scuro** |
| <img src="../../docs/screenshots/it/phone-settings.webp" width="180" alt="Impostazioni"> | <img src="../../docs/screenshots/it/phone-sync.webp" width="180" alt="Dispositivi e sincronizzazione"> | <img src="../../docs/screenshots/it/phone-backup.webp" width="180" alt="Backup"> | <img src="../../docs/screenshots/it/phone-lock.webp" width="180" alt="Schermata di blocco"> | <img src="../../docs/screenshots/it/phone-dark.webp" width="180" alt="Aspetto scuro"> |

### Computer

| | |
|:---:|:---:|
| <img src="../../docs/screenshots/it/desktop-lock.webp" alt="Schermata di blocco"><br>Schermata di blocco | <img src="../../docs/screenshots/it/desktop-edit.webp" alt="Modifica"><br>Modifica |
| <img src="../../docs/screenshots/it/desktop-generator.webp" alt="Generatore"><br>Generatore | <img src="../../docs/screenshots/it/desktop-health.webp" alt="Rapporto sulla salute"><br>Rapporto sulla salute |
| <img src="../../docs/screenshots/it/desktop-sync.webp" alt="Dispositivi e sincronizzazione"><br>Dispositivi e sincronizzazione | <img src="../../docs/screenshots/it/desktop-settings.webp" alt="Impostazioni"><br>Impostazioni |
| <img src="../../docs/screenshots/it/desktop-backup.webp" alt="Backup"><br>Backup | <img src="../../docs/screenshots/it/desktop-restore.webp" alt="Ripristina da backup"><br>Ripristina da backup |
| <img src="../../docs/screenshots/it/desktop-dark.webp" alt="Aspetto scuro"><br>Aspetto scuro | |

## Progettazione della sicurezza

Keystow non è stata sottoposta a revisione da parte di terzi. Questa sezione descrive ciò che il codice fa oggi; le revisioni sono benvenute.

### Password principale e chiavi

- La password principale non viene mai salvata né inviata da nessuna parte. Se la dimentichi, nessuno può recuperare la cassaforte.
- PBKDF2-HMAC-SHA256, con 600.000 iterazioni e un salt casuale di 16 byte, trasforma la password principale in una chiave principale. HKDF-SHA256 ne deriva poi due chiavi separate da 256 bit: una per il database e una per il contenuto degli elementi. Vedi [`key_derivation.dart`](../../lib/core/crypto/key_derivation.dart).
- Dopo 5 tentativi errati di fila, l’app ti fa aspettare prima di ogni nuovo tentativo: 30 secondi, poi 1, 5 e 15 minuti. L’estensione iOS per l’inserimento automatico condivide lo stesso contatore.

### Dati salvati

- L’intero database è crittografato con [SQLCipher](https://www.zetetic.net/sqlcipher/). L’app si rifiuta di creare una cassaforte se la libreria SQLite caricata non è SQLCipher, e senza di essa una cassaforte crittografata non si può aprire.
- Il contenuto degli elementi (password, chiavi dei codici di verifica, numeri di carta, note e così via) viene crittografato una seconda volta con AES-256-GCM e un nonce casuale a ogni scrittura. I titoli, il sottotitolo mostrato nell’elenco (come il nome utente) e i nomi delle categorie hanno solo il livello di SQLCipher. Vedi [`field_encryptor.dart`](../../lib/core/crypto/field_encryptor.dart).
- Due cose si trovano fuori dal database crittografato: le immagini delle icone personalizzate, come normali file nella cartella privata dell’app; e, se attivi l’inserimento automatico su iOS, il sito web e il nome utente di ogni login, che iOS conserva per mostrare i suggerimenti sopra la tastiera. Nessuna delle due contiene password.
- Con lo sblocco biometrico attivo, le chiavi di sblocco sono conservate nell’archivio sicuro del sistema (Keychain o Keystore). È disattivato finché non lo attivi tu.

### Mentre l’app è aperta

- La cassaforte si blocca quando esci dall’app o smetti di usarla, dopo 30 secondi per impostazione predefinita. Il tempo si può cambiare o disattivare. Al blocco, le chiavi vengono cancellate dalla memoria, per quanto Dart lo consente.
- Una password copiata viene cancellata dagli appunti dopo 30 secondi ed è contrassegnata come riservata, così la cronologia degli appunti e gli appunti su cloud la ignorano dove il sistema lo supporta.
- Android blocca le istantanee dello schermo per impostazione predefinita. iOS nasconde il contenuto nel selettore delle app.

### Sincronizzazione in rete locale

- Ogni connessione usa il [protocollo Noise](https://noiseprotocol.org/) con Curve25519, ChaCha20-Poly1305 e SHA-256. L’implementazione è in [`noise.dart`](../../lib/features/sync/transport/noise.dart) ed è verificata con vettori di test pubblicati.
- L’abbinamento tramite codice QR usa l’handshake `XKpsk3`; il codice contiene la chiave pubblica dell’altro dispositivo e un segreto monouso. Due computer usano `XX`, e tu confronti un numero di 6 cifre sui due schermi.
- Le connessioni successive usano `IK`: ogni lato conosce già la chiave pubblica dell’altro, e i dispositivi non abbinati vengono rifiutati.
- I dispositivi si sincronizzano solo mentre entrambe le casseforti sono sbloccate. Su un computer, la sincronizzazione degli appunti continua se è bloccata solo la cassaforte e si ferma mentre è attiva la schermata di blocco del sistema.

### Backup

- Un file `.pvbak` è uno ZIP che contiene il salt per la derivazione della chiave e un blocco di dati AES-256-GCM con i tuoi elementi, le categorie e le icone personalizzate. Viene crittografato prima di uscire dall’app e si apre con la password principale che avevi quando è stato creato.
- I backup automatici conservano i 3 file più recenti, più uno per ciascuno degli ultimi 7 giorni in cui esiste un backup.
- L’accesso a Google viene usato solo per eseguire il backup su Google Drive o ripristinare da lì.

Per segnalare una vulnerabilità, segui [SECURITY.md](../../SECURITY.md) e non aprire una issue pubblica.

## Compilare dal codice sorgente

Ti serve [Flutter](https://docs.flutter.dev/get-started/install) 3.44.9, l’unica versione con cui questo progetto è provato. Con [fvm](https://fvm.app/), esegui `fvm use 3.44.9` e metti `fvm` davanti ai comandi seguenti.

```bash
flutter pub get
```

### iOS e macOS

Ti servono Xcode e CocoaPods. I plugin sono collegati tramite CocoaPods, quindi disattiva Swift Package Manager per queste build:

```bash
export FLUTTER_SWIFT_PACKAGE_MANAGER=false
flutter build ios --simulator --debug
```

La build per il simulatore non richiede firma. Per macOS e per un iPhone reale ti serve un tuo team Apple Developer:

1. Copia `Signing.example.xcconfig` in `Signing.local.xcconfig` e inserisci il tuo Team ID. Git ignora questo file.
2. Sostituisci il bundle ID con il tuo: `com.asen.password` su iOS e Android, e quello in `macos/Runner/Configs/AppInfo.xcconfig` su macOS. Su iOS sostituisci anche l’App Group e il container iCloud. È l’App Group che permette all’estensione per l’inserimento automatico di leggere la cassaforte.
3. Per il backup su Google Drive, crea un tuo client OAuth e sostituisci `GIDClientID` e lo schema URL corrispondente in `ios/Runner/Info.plist`.

Poi compila per macOS:

```bash
flutter build macos --debug
```

La build di debug si chiama “Keystow Dev” e tiene i suoi dati separati da quelli dell’app pubblicata.

### Android

```bash
flutter build apk --release
```

Senza `android/key.properties`, le build di release sono firmate con la chiave di debug. Il backup su Google Drive richiede un client OAuth registrato per il tuo nome di pacchetto e il tuo certificato di firma. Imposta `KEYSTOW_DEV=1` per creare una copia con l’ID `com.asen.password.dev`, installabile accanto a quella normale.

### Windows

Ti serve Visual Studio con il carico di lavoro “Sviluppo di applicazioni desktop con C++”.

```bash
flutter build windows --release
```

### Linux

```bash
sudo apt-get install clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev libsecret-1-dev libssl-dev libstdc++-12-dev
flutter build linux --release
```

Una build funziona solo su sistemi con la stessa glibc o una più recente. Per questo la CI compila su Ubuntu 22.04.

## Eseguire i test

```bash
flutter analyze lib test integration_test tool/ui_test
flutter test
```

La serie completa comprende più di 2.000 test e richiede alcuni minuti. Su Linux installa prima `libsqlite3-dev`.

`integration_test/` viene eseguito su un dispositivo o un simulatore e controlla, tra l’altro, che il database sia davvero crittografato. **Cancella la cassaforte dell’app in cui viene eseguito**, quindi usalo solo con un’installazione di prova. `tool/ui_test/` comanda l’app desktop con input reali di mouse e tastiera; i workflow in `.github/workflows/` mostrano come si avvia.

## Struttura del progetto

```text
lib/
  core/        crittografia, database, blocco, tema, navigazione, struttura desktop
  features/
    auth/        prima configurazione, sblocco
    vault/       elementi, cestino, rapporto sulla salute, ricerca
    categories/  categorie
    generator/   password, passphrase, PIN
    sync/        abbinamento, canale crittografato, unione, appunti
    settings/    impostazioni, backup, importazione ed esportazione
  l10n/        testi in 14 lingue
packages/
  lan_discovery/  trova i dispositivi nella rete locale
ios/AutofillExtension/  estensione iOS per l’inserimento automatico (Swift)
android/app/src/main/kotlin/…/autofill/  servizio Android per l’inserimento automatico (Kotlin)
macos/Runner/  barra dei menu, finestra rapida, scorciatoia globale (Swift)
test/          test unitari e dei widget; chiavi e password in test/fixtures sono dati di prova pubblici
integration_test/  test eseguiti su un dispositivo
tool/          script per icone, font, traduzioni e test dell’interfaccia desktop
```

I commenti nel codice sono in cinese.

## Privacy e feedback

- [Informativa sulla privacy](https://senjanson.github.io/keystow-support/privacy.html)
- Domande, bug e idee: [issue di keystow-support](https://github.com/senjanson/keystow-support/issues). Non inserire password reali, file di backup o dati personali.
- Problemi di sicurezza: [SECURITY.md](../../SECURITY.md)

## Licenza

Keystow è pubblicata con la [GNU General Public License v3.0](../../LICENSE). Puoi usarla, studiarla, modificarla e condividerla; se distribuisci una versione modificata, devi pubblicarne il codice sorgente con la stessa licenza. Il materiale elencato di seguito ha condizioni proprie e non è coperto da questa licenza.

## Materiale di terzi e marchi

**Icone dei marchi.** `assets/icons/brands/` contiene i loghi di siti web e app, usati solo per farti riconoscere i tuoi elementi. Questi nomi e loghi sono marchi dei rispettivi proprietari. Non sono coperti dalla GPL, e Keystow non è affiliata a nessuna di queste aziende, né approvata o sponsorizzata da esse. Se possiedi uno di questi marchi e vuoi che venga rimosso o cambiato, [apri una issue](https://github.com/senjanson/keystow-support/issues) e ce ne occuperemo.

**Font.** Figtree, Geologica, JetBrains Mono, Rubik e Noto Sans SC, TC, JP e KR, con la SIL Open Font License 1.1. Alcuni file sono sottoinsiemi e sono stati rinominati. I testi delle licenze sono in [`assets/fonts/licenses/`](../../assets/fonts/licenses/).

**Elenco di parole.** Il generatore di passphrase usa la [EFF Large Wordlist](https://www.eff.org/dice), © Electronic Frontier Foundation, con licenza [CC BY 3.0 US](https://creativecommons.org/licenses/by/3.0/us/). Sono state tolte quattro parole con il trattino.

**SQLCipher.** © Zetetic LLC, con una licenza in stile BSD.

**Dati di prova.** Gli esempi KeePass in `test/fixtures/kdbx/` provengono da kdbxweb, con [licenza MIT](../../test/fixtures/kdbx/LICENSE).

I pacchetti Dart e Flutter mantengono le proprie licenze. L’app le elenca tutte in Impostazioni → Info → Licenze open source.
