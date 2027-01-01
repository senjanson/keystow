<div align="center">

<img src="../../assets/icon/app_icon.png" width="112" alt="Keystow">

# Keystow

**Un gestor de contraseñas sin conexión. Tu caja fuerte se queda en tus propios dispositivos, cifrada.**

[English](../../README.md) · [简体中文](../../README.zh-CN.md) · [繁體中文](README.zh-Hant.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · Español · [Italiano](README.it.md) · [Português (Brasil)](README.pt-BR.md) · [Türkçe](README.tr.md) · [Русский](README.ru.md) · [Tiếng Việt](README.vi.md) · [العربية](README.ar.md)

*Este documento es una traducción. Si hay diferencias, prevalece la [versión en inglés](../../README.md).*

[App Store (iPhone)](https://apps.apple.com/app/id6848472509) ·
[Política de privacidad](https://senjanson.github.io/keystow-support/privacy.html) ·
[Comentarios](https://github.com/senjanson/keystow-support/issues) ·
[Seguridad](../../SECURITY.md)

</div>

<img src="../../docs/screenshots/es/desktop-vault.webp" alt="Keystow en un ordenador: la lista de elementos a la izquierda y un inicio de sesión con su código de verificación a la derecha">

## Acerca de Keystow

Keystow guarda inicios de sesión, tarjetas, identidades y notas seguras en una base de datos cifrada en tu dispositivo. No hay que crear ninguna cuenta y no existe un servidor de Keystow. Si usas varios dispositivos, se sincronizan directamente entre sí por tu red local. Si quieres una copia en otro lugar, Keystow puede guardar copias de seguridad cifradas en tu propio iCloud Drive o Google Drive.

Está escrito en Flutter, con código nativo para el autorrelleno, la ventana rápida de macOS y la búsqueda de dispositivos en la red local.

## Contenido

- [Acerca de Keystow](#acerca-de-keystow)
- [Funciones](#funciones)
- [Plataformas](#plataformas)
- [Capturas de pantalla](#capturas-de-pantalla)
- [Diseño de seguridad](#diseño-de-seguridad)
- [Compilar desde el código fuente](#compilar-desde-el-código-fuente)
- [Ejecutar las pruebas](#ejecutar-las-pruebas)
- [Estructura del proyecto](#estructura-del-proyecto)
- [Privacidad y comentarios](#privacidad-y-comentarios)
- [Licencia](#licencia)
- [Material de terceros y marcas](#material-de-terceros-y-marcas)

## Funciones

**Caja fuerte**

- Inicios de sesión, tarjetas, identidades y notas seguras, con categorías, favoritos, notas y campos personalizados
- Códigos de autenticación de dos factores (TOTP) junto al inicio de sesión; se añaden escaneando un código QR, eligiendo una imagen o escribiendo la clave
- Historial de contraseñas de cada inicio de sesión y una papelera que se vacía sola a los 30 días
- Informe de estado que detecta contraseñas débiles y reutilizadas, calculado en el dispositivo
- Cada elemento tiene su propia llave, con forma y color propios, para reconocerlo fácilmente en la lista

**Generador**

- Contraseñas aleatorias (4–64 caracteres), frases de contraseña (3–8 palabras) y PIN (4–12 dígitos)

**Autorrelleno**

- Extensión de proveedor de credenciales para iOS y servicio de autorrelleno para Android, ambos con su propia pantalla de desbloqueo
- Los códigos de verificación se pueden rellenar en iOS 18 y posteriores, o copiar al rellenar una contraseña

**Sincronización entre tus dispositivos**

- Sincronización de la caja fuerte por la red local, sin ningún servidor de por medio
- Enlace mediante un código QR o, entre dos ordenadores, comparando un número de 6 dígitos
- Si el mismo elemento se cambió en dos dispositivos, se conservan ambas versiones y tú eliges
- La primera combinación se puede deshacer durante 7 días
- Sincronización opcional del portapapeles, que se configura en cada dispositivo

**Copia de seguridad, importación y exportación**

- Copias de seguridad cifradas automáticas en la carpeta que elijas y, en el teléfono, también en iCloud Drive o Google Drive
- Importación desde Bitwarden (CSV, JSON y JSON protegido con contraseña), 1Password (CSV y 1PUX), KeePass y KeePassXC (KDBX, XML y CSV), LastPass, Dashlane, Enpass, Chrome, Edge, Firefox y Safari
- Exportación como copia de seguridad cifrada o, tras una advertencia, como CSV o JSON sin cifrar

**En todas partes**

- 14 idiomas: alemán, árabe, chino (simplificado y tradicional), coreano, español, francés, inglés, italiano, japonés, portugués, ruso, turco y vietnamita
- Aspecto claro y oscuro, y un diseño de dos páginas para iPhone Duo y las ventanas de escritorio

## Plataformas

| Plataforma | Estado | Autorrelleno | Desbloqueo biométrico | Copia en la nube | Sincronización por red local |
|---|---|---|---|---|---|
| iPhone (iOS 15.5+) | Disponible en el [App Store](https://apps.apple.com/app/id6848472509) | Sí | Face ID, Touch ID | iCloud Drive, Google Drive | Sí |
| Android 10+ | Funciona; aún no está en ninguna tienda | Sí | Sí | Google Drive | Sí |
| macOS 12+ | Funciona; aún sin publicar | No | Touch ID | No | Sí |
| Windows | En desarrollo | No | Sin verificar | No | Sí |
| Linux | En desarrollo | No | No | No | Sí |

- En macOS hay además una ventana rápida en la barra de menús con un atajo global, y la caja fuerte se bloquea cuando el Mac entra en reposo.
- Las versiones de Windows y Linux se comprueban con pruebas de interfaz automáticas en GitHub Actions. Todavía no tienen icono en la bandeja del sistema, atajo global ni instalador. Allí se ha probado el enlace entre dos apps en el mismo sistema; la sincronización con un teléfono o un Mac reales, todavía no.
- En Linux, la app no se abre sin libsecret. Instálalo antes: `sudo apt install libsecret-1-0` en Debian y Ubuntu, `sudo dnf install libsecret` en Fedora, `sudo pacman -S libsecret` en Arch.
- En Linux, la sincronización necesita un depósito de claves del sistema (GNOME Keyring o KWallet) y Avahi para buscar dispositivos.

## Capturas de pantalla

Las capturas se generan con el propio código de interfaz de la app y datos inventados.

### Teléfono

| Caja fuerte | Elemento | Editar | Generador | Informe de estado |
|:---:|:---:|:---:|:---:|:---:|
| <img src="../../docs/screenshots/es/phone-vault.webp" width="180" alt="Caja fuerte"> | <img src="../../docs/screenshots/es/phone-detail.webp" width="180" alt="Elemento"> | <img src="../../docs/screenshots/es/phone-edit.webp" width="180" alt="Editar"> | <img src="../../docs/screenshots/es/phone-generator.webp" width="180" alt="Generador"> | <img src="../../docs/screenshots/es/phone-health.webp" width="180" alt="Informe de estado"> |
| **Ajustes** | **Dispositivos y sincronización** | **Copia de seguridad** | **Pantalla de bloqueo** | **Aspecto oscuro** |
| <img src="../../docs/screenshots/es/phone-settings.webp" width="180" alt="Ajustes"> | <img src="../../docs/screenshots/es/phone-sync.webp" width="180" alt="Dispositivos y sincronización"> | <img src="../../docs/screenshots/es/phone-backup.webp" width="180" alt="Copia de seguridad"> | <img src="../../docs/screenshots/es/phone-lock.webp" width="180" alt="Pantalla de bloqueo"> | <img src="../../docs/screenshots/es/phone-dark.webp" width="180" alt="Aspecto oscuro"> |

### Ordenador

| | |
|:---:|:---:|
| <img src="../../docs/screenshots/es/desktop-lock.webp" alt="Pantalla de bloqueo"><br>Pantalla de bloqueo | <img src="../../docs/screenshots/es/desktop-edit.webp" alt="Editar"><br>Editar |
| <img src="../../docs/screenshots/es/desktop-generator.webp" alt="Generador"><br>Generador | <img src="../../docs/screenshots/es/desktop-health.webp" alt="Informe de estado"><br>Informe de estado |
| <img src="../../docs/screenshots/es/desktop-sync.webp" alt="Dispositivos y sincronización"><br>Dispositivos y sincronización | <img src="../../docs/screenshots/es/desktop-settings.webp" alt="Ajustes"><br>Ajustes |
| <img src="../../docs/screenshots/es/desktop-backup.webp" alt="Copia de seguridad"><br>Copia de seguridad | <img src="../../docs/screenshots/es/desktop-restore.webp" alt="Restaurar copia de seguridad"><br>Restaurar copia de seguridad |
| <img src="../../docs/screenshots/es/desktop-dark.webp" alt="Aspecto oscuro"><br>Aspecto oscuro | |

## Diseño de seguridad

Keystow no ha sido auditado por terceros. Esta sección describe lo que hace el código hoy; las revisiones son bienvenidas.

### Contraseña maestra y claves

- La contraseña maestra nunca se guarda ni se envía a ningún sitio. Si la olvidas, nadie puede recuperar la caja fuerte.
- PBKDF2-HMAC-SHA256, con 600.000 iteraciones y una sal aleatoria de 16 bytes, convierte la contraseña maestra en una clave maestra. Después, HKDF-SHA256 deriva dos claves independientes de 256 bits: una para la base de datos y otra para el contenido de los elementos. Consulta [`key_derivation.dart`](../../lib/core/crypto/key_derivation.dart).
- Tras 5 intentos fallidos seguidos, la app te hace esperar antes de cada nuevo intento: 30 segundos y luego 1, 5 y 15 minutos. La extensión de autorrelleno de iOS comparte el mismo contador.

### Datos almacenados

- Toda la base de datos está cifrada con [SQLCipher](https://www.zetetic.net/sqlcipher/). La app se niega a crear una caja fuerte si la biblioteca SQLite cargada no es SQLCipher, y una caja fuerte cifrada no se puede abrir sin ella.
- El contenido de los elementos (contraseñas, claves de los códigos de verificación, números de tarjeta, notas, etc.) se cifra una segunda vez con AES-256-GCM y un nonce aleatorio en cada escritura. Los títulos, el subtítulo que se ve en la lista (como el nombre de usuario) y los nombres de las categorías solo tienen la capa de SQLCipher. Consulta [`field_encryptor.dart`](../../lib/core/crypto/field_encryptor.dart).
- Hay dos cosas que se guardan fuera de la base de datos cifrada: las imágenes de los iconos personalizados, como archivos normales en la carpeta privada de la app; y, si activas el autorrelleno de iOS, el sitio web y el nombre de usuario de cada inicio de sesión, que iOS conserva para mostrar sugerencias sobre el teclado. Ninguna de las dos contiene contraseñas.
- Con el desbloqueo biométrico activado, las claves de desbloqueo se guardan en el almacenamiento seguro del sistema (Keychain o Keystore). Está desactivado hasta que tú lo actives.

### Mientras la app está abierta

- La caja fuerte se bloquea cuando sales de la app o dejas de usarla, a los 30 segundos de forma predeterminada. El tiempo se puede cambiar o desactivar. Al bloquearse, las claves se borran de la memoria en la medida en que Dart lo permite.
- Una contraseña copiada se borra del portapapeles a los 30 segundos y se marca como confidencial para que los historiales y los portapapeles en la nube la omitan, si el sistema lo admite.
- Android bloquea las capturas de pantalla de forma predeterminada. iOS oculta el contenido en el selector de apps.

### Sincronización por red local

- Todas las conexiones usan el [protocolo Noise](https://noiseprotocol.org/) con Curve25519, ChaCha20-Poly1305 y SHA-256. La implementación está en [`noise.dart`](../../lib/features/sync/transport/noise.dart) y se comprueba con vectores de prueba publicados.
- El enlace por código QR usa la negociación `XKpsk3`; el código contiene la clave pública del otro dispositivo y un secreto de un solo uso. Dos ordenadores usan `XX`, y tú comparas un número de 6 dígitos en ambas pantallas.
- Las conexiones posteriores usan `IK`: cada lado ya conoce la clave pública del otro, y los dispositivos no enlazados se rechazan.
- Los dispositivos solo se sincronizan mientras ambas cajas fuertes están desbloqueadas. En un ordenador, la sincronización del portapapeles continúa si solo está bloqueada la caja fuerte y se detiene mientras está activa la pantalla de bloqueo del sistema.

### Copias de seguridad

- Un archivo `.pvbak` es un ZIP que contiene la sal de derivación de claves y un bloque de datos AES-256-GCM con tus elementos, categorías e iconos personalizados. Se cifra antes de salir de la app y se abre con la contraseña maestra que tenías cuando se creó.
- Las copias automáticas conservan los 3 archivos más recientes, más uno por cada uno de los últimos 7 días que tengan copia.
- El inicio de sesión de Google solo se usa al hacer copias en Google Drive o restaurar desde allí.

Para informar de una vulnerabilidad, sigue [SECURITY.md](../../SECURITY.md) y no abras una issue pública.

## Compilar desde el código fuente

Necesitas [Flutter](https://docs.flutter.dev/get-started/install) 3.44.9, la única versión con la que se prueba este proyecto. Con [fvm](https://fvm.app/), ejecuta `fvm use 3.44.9` y escribe `fvm` delante de los comandos siguientes.

```bash
flutter pub get
```

### iOS y macOS

Necesitas Xcode y CocoaPods. Los plugins se enlazan mediante CocoaPods, así que desactiva Swift Package Manager para estas compilaciones:

```bash
export FLUTTER_SWIFT_PACKAGE_MANAGER=false
flutter build ios --simulator --debug
```

La compilación para el simulador no necesita firma. Para macOS y para un iPhone real necesitas tu propio equipo de Apple Developer:

1. Copia `Signing.example.xcconfig` como `Signing.local.xcconfig` y escribe tu Team ID. Git ignora este archivo.
2. Sustituye el bundle ID por el tuyo: `com.asen.password` en iOS y Android, y el que está en `macos/Runner/Configs/AppInfo.xcconfig` en macOS. En iOS, sustituye también el App Group y el contenedor de iCloud. El App Group es lo que permite a la extensión de autorrelleno leer la caja fuerte.
3. Para la copia en Google Drive, crea tu propio cliente OAuth y sustituye `GIDClientID` y el esquema de URL correspondiente en `ios/Runner/Info.plist`.

Después, compila para macOS:

```bash
flutter build macos --debug
```

La versión de depuración se llama “Keystow Dev” y guarda sus datos aparte de los de la app publicada.

### Android

```bash
flutter build apk --release
```

Sin `android/key.properties`, las compilaciones de lanzamiento se firman con la clave de depuración. La copia en Google Drive necesita un cliente OAuth registrado para tu nombre de paquete y tu certificado de firma. Define `KEYSTOW_DEV=1` para compilar una copia con el ID `com.asen.password.dev`, que se puede instalar junto a la normal.

### Windows

Necesitas Visual Studio con la carga de trabajo “Desarrollo para el escritorio con C++”.

```bash
flutter build windows --release
```

### Linux

```bash
sudo apt-get install clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev libsecret-1-dev libssl-dev libstdc++-12-dev
flutter build linux --release
```

Una compilación solo funciona en sistemas con la misma versión de glibc o una más reciente. Por eso la CI compila en Ubuntu 22.04.

## Ejecutar las pruebas

```bash
flutter analyze lib test integration_test tool/ui_test
flutter test
```

La serie completa tiene más de 2.000 pruebas y tarda varios minutos. En Linux, instala primero `libsqlite3-dev`.

`integration_test/` se ejecuta en un dispositivo o simulador y comprueba, entre otras cosas, que la base de datos está realmente cifrada. **Borra la caja fuerte de la app en la que se ejecuta**, así que úsalo solo con una instalación de prueba. `tool/ui_test/` maneja la app de escritorio con entradas reales de ratón y teclado; los flujos de trabajo de `.github/workflows/` muestran cómo se inicia.

## Estructura del proyecto

```text
lib/
  core/        cifrado, base de datos, bloqueo, tema, rutas, marco de escritorio
  features/
    auth/        primera configuración, desbloqueo
    vault/       elementos, papelera, informe de estado, búsqueda
    categories/  categorías
    generator/   contraseñas, frases de contraseña, PIN
    sync/        enlace, canal cifrado, combinación, portapapeles
    settings/    ajustes, copia de seguridad, importar y exportar
  l10n/        textos en 14 idiomas
packages/
  lan_discovery/  busca dispositivos en la red local
ios/AutofillExtension/  extensión de autorrelleno de iOS (Swift)
android/app/src/main/kotlin/…/autofill/  servicio de autorrelleno de Android (Kotlin)
macos/Runner/  barra de menús, ventana rápida, atajo global (Swift)
test/          pruebas unitarias y de widgets; las claves y contraseñas de test/fixtures son datos de prueba públicos
integration_test/  pruebas que se ejecutan en un dispositivo
tool/          scripts para iconos, tipos de letra, traducciones y pruebas de interfaz de escritorio
```

Los comentarios del código están en chino.

## Privacidad y comentarios

- [Política de privacidad](https://senjanson.github.io/keystow-support/privacy.html)
- Preguntas, errores e ideas: [issues de keystow-support](https://github.com/senjanson/keystow-support/issues). No incluyas contraseñas reales, archivos de copia de seguridad ni datos personales.
- Problemas de seguridad: [SECURITY.md](../../SECURITY.md)

## Licencia

Keystow se publica bajo la [Licencia Pública General de GNU v3.0](../../LICENSE). Puedes usarlo, estudiarlo, modificarlo y compartirlo; si distribuyes una versión modificada, debes publicar su código fuente bajo la misma licencia. El material que se indica a continuación tiene sus propias condiciones y no está cubierto por esta licencia.

## Material de terceros y marcas

**Iconos de marcas.** `assets/icons/brands/` contiene logotipos de sitios web y apps, que solo se usan para que reconozcas tus propios elementos. Estos nombres y logotipos son marcas de sus propietarios. No están cubiertos por la GPL, y Keystow no está afiliado a ninguna de estas empresas ni cuenta con su aprobación o patrocinio. Si eres titular de una de estas marcas y quieres que se retire o se cambie, [abre una issue](https://github.com/senjanson/keystow-support/issues) y nos ocuparemos de ello.

**Tipos de letra.** Figtree, Geologica, JetBrains Mono, Rubik y Noto Sans SC, TC, JP y KR, bajo la SIL Open Font License 1.1. Algunos archivos son subconjuntos y tienen otro nombre. Los textos de las licencias están en [`assets/fonts/licenses/`](../../assets/fonts/licenses/).

**Lista de palabras.** El generador de frases de contraseña usa la [EFF Large Wordlist](https://www.eff.org/dice), © Electronic Frontier Foundation, bajo [CC BY 3.0 US](https://creativecommons.org/licenses/by/3.0/us/). Se quitaron cuatro palabras con guion.

**SQLCipher.** © Zetetic LLC, bajo una licencia de tipo BSD.

**Datos de prueba.** Los ejemplos de KeePass de `test/fixtures/kdbx/` proceden de kdbxweb, bajo la [licencia MIT](../../test/fixtures/kdbx/LICENSE).

Los paquetes de Dart y Flutter conservan sus propias licencias. La app las muestra todas en Ajustes → Información → Licencias de código abierto.
