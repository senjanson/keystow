<div align="center">

<img src="../../assets/icon/app_icon.png" width="112" alt="Keystow">

# Keystow

**Un gestionnaire de mots de passe hors ligne. Votre coffre-fort reste sur vos propres appareils, chiffré.**

[English](../../README.md) · [简体中文](../../README.zh-CN.md) · [繁體中文](README.zh-Hant.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Deutsch](README.de.md) · Français · [Español](README.es.md) · [Italiano](README.it.md) · [Português (Brasil)](README.pt-BR.md) · [Türkçe](README.tr.md) · [Русский](README.ru.md) · [Tiếng Việt](README.vi.md) · [العربية](README.ar.md)

*Ce document est une traduction. En cas de différence, la [version anglaise](../../README.md) fait foi.*

[App Store (iPhone)](https://apps.apple.com/app/id6848472509) ·
[Politique de confidentialité](https://senjanson.github.io/keystow-support/privacy.html) ·
[Commentaires](https://github.com/senjanson/keystow-support/issues) ·
[Sécurité](../../SECURITY.md)

</div>

<img src="../../docs/screenshots/fr/desktop-vault.webp" alt="Keystow sur un ordinateur : la liste des éléments à gauche, un identifiant et son code de validation à droite">

## Présentation

Keystow conserve vos identifiants, cartes, identités et notes sécurisées dans une base de données chiffrée sur votre appareil. Il n’y a aucun compte à créer et aucun serveur Keystow. Si vous utilisez plusieurs appareils, ils se synchronisent directement entre eux sur votre réseau local. Si vous souhaitez une copie ailleurs, Keystow peut enregistrer des sauvegardes chiffrées dans votre propre iCloud Drive ou Google Drive.

L’app est écrite en Flutter, avec du code natif pour le remplissage automatique, la fenêtre rapide de macOS et la recherche d’appareils sur le réseau local.

## Sommaire

- [Présentation](#présentation)
- [Fonctionnalités](#fonctionnalités)
- [Plateformes](#plateformes)
- [Captures d’écran](#captures-décran)
- [Conception de la sécurité](#conception-de-la-sécurité)
- [Compiler depuis les sources](#compiler-depuis-les-sources)
- [Lancer les tests](#lancer-les-tests)
- [Structure du projet](#structure-du-projet)
- [Confidentialité et commentaires](#confidentialité-et-commentaires)
- [Licence](#licence)
- [Éléments tiers et marques](#éléments-tiers-et-marques)

## Fonctionnalités

**Coffre-fort**

- Identifiants, cartes, identités et notes sécurisées, avec catégories, favoris, notes et champs personnalisés
- Codes d’identification à deux facteurs (TOTP) à côté de l’identifiant ; ajoutez-les en scannant un QR code, en choisissant une image ou en saisissant la clé
- Historique des mots de passe pour chaque identifiant, et une corbeille qui se vide toute seule après 30 jours
- Rapport de santé qui repère les mots de passe faibles et réutilisés, calculé sur l’appareil
- Chaque élément reçoit sa propre clé, avec sa forme et sa couleur, pour être facile à repérer dans la liste

**Générateur**

- Mots de passe aléatoires (4–64 caractères), phrases secrètes (3–8 mots) et codes PIN (4–12 chiffres)

**Remplissage automatique**

- Extension de fournisseur d’identifiants pour iOS et service de remplissage automatique pour Android, chacun avec son propre écran de déverrouillage
- Les codes de validation peuvent être remplis à partir d’iOS 18, ou copiés lors du remplissage d’un mot de passe

**Synchronisation entre vos appareils**

- Synchronisation du coffre-fort sur le réseau local, sans serveur intermédiaire
- Jumelage en scannant un QR code ou, entre deux ordinateurs, en comparant un nombre à 6 chiffres
- Quand le même élément a été modifié sur deux appareils, les deux versions sont conservées et vous choisissez
- La première fusion peut être annulée pendant 7 jours
- Synchronisation facultative du presse-papiers, réglable pour chaque appareil

**Sauvegarde, import et export**

- Sauvegardes chiffrées automatiques dans le dossier de votre choix, et aussi sur iCloud Drive ou Google Drive depuis un téléphone
- Import depuis Bitwarden (CSV, JSON et JSON protégé par mot de passe), 1Password (CSV et 1PUX), KeePass et KeePassXC (KDBX, XML et CSV), LastPass, Dashlane, Enpass, Chrome, Edge, Firefox et Safari
- Export en sauvegarde chiffrée, ou en clair au format CSV ou JSON après un avertissement

**Partout**

- 14 langues : allemand, anglais, arabe, chinois (simplifié et traditionnel), coréen, espagnol, français, italien, japonais, portugais, russe, turc et vietnamien
- Apparences claire et sombre, et une mise en page sur deux pages pour iPhone Duo et les fenêtres d’ordinateur

## Plateformes

| Plateforme | État | Remplissage automatique | Déverrouillage biométrique | Sauvegarde cloud | Synchronisation sur le réseau local |
|---|---|---|---|---|---|
| iPhone (iOS 15.5+) | Disponible sur l’[App Store](https://apps.apple.com/app/id6848472509) | Oui | Face ID, Touch ID | iCloud Drive, Google Drive | Oui |
| Android 10+ | Fonctionne ; pas encore sur un store | Oui | Oui | Google Drive | Oui |
| macOS 12+ | Fonctionne ; pas encore publié | Non | Touch ID | Non | Oui |
| Windows | En développement | Non | Non vérifié | Non | Oui |
| Linux | En développement | Non | Non | Non | Oui |

- Sur macOS, une fenêtre rapide est aussi accessible depuis la barre des menus avec un raccourci global, et le coffre-fort se verrouille quand le Mac se met en veille.
- Les versions Windows et Linux sont vérifiées par des tests d’interface automatisés sur GitHub Actions. Elles n’ont pas encore d’icône dans la zone de notification, de raccourci global ni de programme d’installation. Le jumelage entre deux apps sur le même système y a été testé ; la synchronisation avec un vrai téléphone ou un Mac ne l’a pas encore été.
- Sous Linux, l’app ne démarre pas sans libsecret. Installez-le d’abord : `sudo apt install libsecret-1-0` sous Debian et Ubuntu, `sudo dnf install libsecret` sous Fedora, `sudo pacman -S libsecret` sous Arch.
- Sous Linux, la synchronisation nécessite un trousseau système (GNOME Keyring ou KWallet) et Avahi pour la recherche d’appareils.

## Captures d’écran

Les captures sont générées à partir du code d’interface de l’app, avec des données fictives.

### Téléphone

| Coffre-fort | Élément | Modifier | Générateur | Rapport de santé |
|:---:|:---:|:---:|:---:|:---:|
| <img src="../../docs/screenshots/fr/phone-vault.webp" width="180" alt="Coffre-fort"> | <img src="../../docs/screenshots/fr/phone-detail.webp" width="180" alt="Élément"> | <img src="../../docs/screenshots/fr/phone-edit.webp" width="180" alt="Modifier"> | <img src="../../docs/screenshots/fr/phone-generator.webp" width="180" alt="Générateur"> | <img src="../../docs/screenshots/fr/phone-health.webp" width="180" alt="Rapport de santé"> |
| **Réglages** | **Appareils et synchronisation** | **Sauvegarde** | **Écran de verrouillage** | **Apparence sombre** |
| <img src="../../docs/screenshots/fr/phone-settings.webp" width="180" alt="Réglages"> | <img src="../../docs/screenshots/fr/phone-sync.webp" width="180" alt="Appareils et synchronisation"> | <img src="../../docs/screenshots/fr/phone-backup.webp" width="180" alt="Sauvegarde"> | <img src="../../docs/screenshots/fr/phone-lock.webp" width="180" alt="Écran de verrouillage"> | <img src="../../docs/screenshots/fr/phone-dark.webp" width="180" alt="Apparence sombre"> |

### Ordinateur

| | |
|:---:|:---:|
| <img src="../../docs/screenshots/fr/desktop-lock.webp" alt="Écran de verrouillage"><br>Écran de verrouillage | <img src="../../docs/screenshots/fr/desktop-edit.webp" alt="Modifier"><br>Modifier |
| <img src="../../docs/screenshots/fr/desktop-generator.webp" alt="Générateur"><br>Générateur | <img src="../../docs/screenshots/fr/desktop-health.webp" alt="Rapport de santé"><br>Rapport de santé |
| <img src="../../docs/screenshots/fr/desktop-sync.webp" alt="Appareils et synchronisation"><br>Appareils et synchronisation | <img src="../../docs/screenshots/fr/desktop-settings.webp" alt="Réglages"><br>Réglages |
| <img src="../../docs/screenshots/fr/desktop-backup.webp" alt="Sauvegarde"><br>Sauvegarde | <img src="../../docs/screenshots/fr/desktop-restore.webp" alt="Restaurer une sauvegarde"><br>Restaurer une sauvegarde |
| <img src="../../docs/screenshots/fr/desktop-dark.webp" alt="Apparence sombre"><br>Apparence sombre | |

## Conception de la sécurité

Keystow n’a pas été audité par un tiers. Cette section décrit ce que fait le code aujourd’hui ; les relectures sont les bienvenues.

### Mot de passe principal et clés

- Le mot de passe principal n’est jamais enregistré ni envoyé où que ce soit. Si vous l’oubliez, personne ne peut récupérer le coffre-fort.
- PBKDF2-HMAC-SHA256, avec 600 000 itérations et un sel aléatoire de 16 octets, transforme le mot de passe principal en clé maîtresse. HKDF-SHA256 en dérive ensuite deux clés distinctes de 256 bits : une pour la base de données et une pour le contenu des éléments. Voir [`key_derivation.dart`](../../lib/core/crypto/key_derivation.dart).
- Après 5 erreurs d’affilée, l’app impose une attente avant chaque nouvel essai : 30 secondes, puis 1, 5 et 15 minutes. L’extension de remplissage automatique iOS partage le même compteur.

### Données enregistrées

- Toute la base de données est chiffrée avec [SQLCipher](https://www.zetetic.net/sqlcipher/). L’app refuse de créer un coffre-fort si la bibliothèque SQLite chargée n’est pas SQLCipher, et un coffre-fort chiffré ne peut pas être ouvert sans elle.
- Le contenu des éléments (mots de passe, clés des codes de validation, numéros de carte, notes, etc.) est chiffré une seconde fois avec AES-256-GCM et un nonce aléatoire à chaque écriture. Les titres, le sous-titre affiché dans la liste (comme le nom d’utilisateur) et les noms de catégories n’ont que la couche SQLCipher. Voir [`field_encryptor.dart`](../../lib/core/crypto/field_encryptor.dart).
- Deux choses sont conservées hors de la base chiffrée : les images des icônes personnalisées, sous forme de fichiers ordinaires dans le dossier privé de l’app ; et, si vous activez le remplissage automatique iOS, le site web et le nom d’utilisateur de chaque identifiant, qu’iOS conserve pour afficher des suggestions au-dessus du clavier. Ni l’un ni l’autre ne contient de mots de passe.
- Lorsque le déverrouillage biométrique est activé, les clés de déverrouillage sont conservées dans le stockage sécurisé du système (Keychain ou Keystore). Il est désactivé tant que vous ne l’activez pas.

### Pendant que l’app est ouverte

- Le coffre-fort se verrouille quand vous quittez l’app ou cessez de l’utiliser, après 30 secondes par défaut. Ce délai peut être modifié ou désactivé. Au verrouillage, les clés sont effacées de la mémoire, dans la mesure où Dart le permet.
- Un mot de passe copié est effacé du presse-papiers après 30 secondes. Il est marqué comme sensible afin que les historiques de presse-papiers et les presse-papiers dans le cloud l’ignorent, lorsque le système le prend en charge.
- Android bloque les captures d’écran par défaut. iOS masque le contenu dans le sélecteur d’apps.

### Synchronisation sur le réseau local

- Chaque connexion utilise le [protocole Noise](https://noiseprotocol.org/) avec Curve25519, ChaCha20-Poly1305 et SHA-256. L’implémentation se trouve dans [`noise.dart`](../../lib/features/sync/transport/noise.dart) et est testée avec des vecteurs de test publiés.
- Le jumelage par QR code utilise la négociation `XKpsk3` ; le code contient la clé publique de l’autre appareil et un secret à usage unique. Deux ordinateurs utilisent `XX`, et vous comparez un nombre à 6 chiffres sur les deux écrans.
- Les connexions suivantes utilisent `IK` : chaque côté connaît déjà la clé publique de l’autre, et les appareils non jumelés sont refusés.
- Les appareils ne se synchronisent que lorsque les deux coffres-forts sont déverrouillés. Sur un ordinateur, la synchronisation du presse-papiers continue si seul le coffre-fort est verrouillé et s’arrête tant que l’écran de verrouillage du système est affiché.

### Sauvegardes

- Un fichier `.pvbak` est un ZIP qui contient le sel de dérivation de clé et un bloc de données AES-256-GCM avec vos éléments, catégories et icônes personnalisées. Il est chiffré avant de quitter l’app et s’ouvre avec le mot de passe principal que vous aviez au moment de sa création.
- Les sauvegardes automatiques conservent les 3 fichiers les plus récents, plus un pour chacun des 7 derniers jours comportant une sauvegarde.
- La connexion à Google n’est utilisée que pour sauvegarder sur Google Drive ou restaurer depuis celui-ci.

Pour signaler une vulnérabilité, suivez [SECURITY.md](../../SECURITY.md) et n’ouvrez pas d’issue publique.

## Compiler depuis les sources

Il vous faut [Flutter](https://docs.flutter.dev/get-started/install) 3.44.9, la seule version avec laquelle ce projet est testé. Avec [fvm](https://fvm.app/), exécutez `fvm use 3.44.9` et placez `fvm` devant les commandes ci-dessous.

```bash
flutter pub get
```

### iOS et macOS

Il vous faut Xcode et CocoaPods. Les plugins sont liés par CocoaPods ; désactivez donc Swift Package Manager pour ces compilations :

```bash
export FLUTTER_SWIFT_PACKAGE_MANAGER=false
flutter build ios --simulator --debug
```

La version pour simulateur ne nécessite aucune signature. Pour macOS et pour un vrai iPhone, il vous faut votre propre équipe Apple Developer :

1. Copiez `Signing.example.xcconfig` vers `Signing.local.xcconfig` et indiquez votre Team ID. Git ignore ce fichier.
2. Remplacez le bundle ID par le vôtre : `com.asen.password` sur iOS et Android, et celui de `macos/Runner/Configs/AppInfo.xcconfig` sur macOS. Sur iOS, remplacez aussi l’App Group et le conteneur iCloud. C’est l’App Group qui permet à l’extension de remplissage automatique de lire le coffre-fort.
3. Pour la sauvegarde Google Drive, créez votre propre client OAuth et remplacez `GIDClientID` et le schéma d’URL correspondant dans `ios/Runner/Info.plist`.

Compilez ensuite pour macOS :

```bash
flutter build macos --debug
```

La version de débogage s’appelle « Keystow Dev » et garde ses données séparées de celles de l’app publiée.

### Android

```bash
flutter build apk --release
```

Sans `android/key.properties`, les versions release sont signées avec la clé de débogage. La sauvegarde Google Drive nécessite un client OAuth enregistré pour votre nom de paquet et votre certificat de signature. Définissez `KEYSTOW_DEV=1` pour compiler une copie avec l’ID `com.asen.password.dev`, installable à côté de la version normale.

### Windows

Il vous faut Visual Studio avec la charge de travail « Développement Desktop en C++ ».

```bash
flutter build windows --release
```

### Linux

```bash
sudo apt-get install clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev libsecret-1-dev libssl-dev libstdc++-12-dev
flutter build linux --release
```

Une version compilée ne fonctionne que sur les systèmes dotés de la même glibc ou d’une plus récente. C’est pourquoi la CI compile sous Ubuntu 22.04.

## Lancer les tests

```bash
flutter analyze lib test integration_test tool/ui_test
flutter test
```

La série complète compte plus de 2 000 tests et dure plusieurs minutes. Sous Linux, installez d’abord `libsqlite3-dev`.

`integration_test/` s’exécute sur un appareil ou un simulateur et vérifie, entre autres, que la base de données est réellement chiffrée. **Il efface le coffre-fort de l’app dans laquelle il s’exécute** ; ne l’utilisez donc qu’avec une installation de test. `tool/ui_test/` pilote l’app de bureau avec de vraies actions à la souris et au clavier ; les workflows de `.github/workflows/` montrent comment le lancer.

## Structure du projet

```text
lib/
  core/        chiffrement, base de données, verrouillage, thème, navigation, enveloppe de bureau
  features/
    auth/        première configuration, déverrouillage
    vault/       éléments, corbeille, rapport de santé, recherche
    categories/  catégories
    generator/   mots de passe, phrases secrètes, codes PIN
    sync/        jumelage, canal chiffré, fusion, presse-papiers
    settings/    réglages, sauvegarde, import et export
  l10n/        textes en 14 langues
packages/
  lan_discovery/  recherche les appareils sur le réseau local
ios/AutofillExtension/  extension de remplissage automatique iOS (Swift)
android/app/src/main/kotlin/…/autofill/  service de remplissage automatique Android (Kotlin)
macos/Runner/  barre des menus, fenêtre rapide, raccourci global (Swift)
test/          tests unitaires et de widgets ; les clés et mots de passe de test/fixtures sont des données de test publiques
integration_test/  tests exécutés sur un appareil
tool/          scripts pour les icônes, les polices, les traductions et les tests d’interface de bureau
```

Les commentaires du code sont en chinois.

## Confidentialité et commentaires

- [Politique de confidentialité](https://senjanson.github.io/keystow-support/privacy.html)
- Questions, bugs et idées : [issues de keystow-support](https://github.com/senjanson/keystow-support/issues). N’y mettez pas de vrais mots de passe, de fichiers de sauvegarde ni de données personnelles.
- Problèmes de sécurité : [SECURITY.md](../../SECURITY.md)

## Licence

Keystow est publié sous la [licence publique générale GNU v3.0](../../LICENSE). Vous pouvez l’utiliser, l’étudier, le modifier et le partager ; si vous distribuez une version modifiée, vous devez publier son code source sous la même licence. Les éléments listés ci-dessous ont leurs propres conditions et ne sont pas couverts par cette licence.

## Éléments tiers et marques

**Icônes de marques.** `assets/icons/brands/` contient les logos de sites web et d’apps, utilisés uniquement pour vous aider à reconnaître vos propres éléments. Ces noms et logos sont des marques de leurs propriétaires. Ils ne sont pas couverts par la GPL, et Keystow n’est ni affilié à ces entreprises, ni approuvé ou sponsorisé par elles. Si l’une de ces marques vous appartient et que vous souhaitez la faire retirer ou modifier, [ouvrez une issue](https://github.com/senjanson/keystow-support/issues) et nous nous en occuperons.

**Polices.** Figtree, Geologica, JetBrains Mono, Rubik et Noto Sans SC, TC, JP et KR, sous licence SIL Open Font License 1.1. Certains fichiers sont des sous-ensembles et ont été renommés. Les textes des licences se trouvent dans [`assets/fonts/licenses/`](../../assets/fonts/licenses/).

**Liste de mots.** Le générateur de phrases secrètes utilise l’[EFF Large Wordlist](https://www.eff.org/dice), © Electronic Frontier Foundation, sous [CC BY 3.0 US](https://creativecommons.org/licenses/by/3.0/us/). Quatre mots avec trait d’union ont été retirés.

**SQLCipher.** © Zetetic LLC, sous une licence de type BSD.

**Données de test.** Les exemples KeePass de `test/fixtures/kdbx/` proviennent de kdbxweb, sous [licence MIT](../../test/fixtures/kdbx/LICENSE).

Les paquets Dart et Flutter conservent leurs propres licences. L’app les liste toutes dans Réglages → À propos → Licences open source.
