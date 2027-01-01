<div align="center">

<img src="../../assets/icon/app_icon.png" width="112" alt="Keystow">

# Keystow

**Um gerenciador de senhas offline. Seu cofre fica nos seus próprios dispositivos, criptografado.**

[English](../../README.md) · [简体中文](../../README.zh-CN.md) · [繁體中文](README.zh-Hant.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Italiano](README.it.md) · Português (Brasil) · [Türkçe](README.tr.md) · [Русский](README.ru.md) · [Tiếng Việt](README.vi.md) · [العربية](README.ar.md)

*Este documento é uma tradução. Em caso de diferença, vale a [versão em inglês](../../README.md).*

[App Store (iPhone)](https://apps.apple.com/app/id6848472509) ·
[Política de privacidade](https://senjanson.github.io/keystow-support/privacy.html) ·
[Feedback](https://github.com/senjanson/keystow-support/issues) ·
[Segurança](../../SECURITY.md)

</div>

<img src="../../docs/screenshots/pt-BR/desktop-vault.webp" alt="Keystow no computador: a lista de itens à esquerda e um login com seu código de verificação à direita">

## Sobre o Keystow

O Keystow guarda logins, cartões, identidades e notas seguras em um banco de dados criptografado no seu dispositivo. Não é preciso criar conta e não existe servidor do Keystow. Se você usa vários dispositivos, eles sincronizam diretamente entre si pela rede local. Se quiser uma cópia em outro lugar, o Keystow pode gravar backups criptografados no seu próprio iCloud Drive ou Google Drive.

Ele é escrito em Flutter, com código nativo para o preenchimento automático, a janela rápida do macOS e a busca de dispositivos na rede local.

## Conteúdo

- [Sobre o Keystow](#sobre-o-keystow)
- [Recursos](#recursos)
- [Plataformas](#plataformas)
- [Capturas de tela](#capturas-de-tela)
- [Projeto de segurança](#projeto-de-segurança)
- [Compilar a partir do código-fonte](#compilar-a-partir-do-código-fonte)
- [Executar os testes](#executar-os-testes)
- [Estrutura do projeto](#estrutura-do-projeto)
- [Privacidade e feedback](#privacidade-e-feedback)
- [Licença](#licença)
- [Material de terceiros e marcas](#material-de-terceiros-e-marcas)

## Recursos

**Cofre**

- Logins, cartões, identidades e notas seguras, com categorias, favoritos, notas e campos personalizados
- Códigos de autenticação de dois fatores (TOTP) ao lado do login; adicione lendo um código QR, escolhendo uma imagem ou digitando a chave
- Histórico de senhas de cada login e uma lixeira que se esvazia sozinha após 30 dias
- Relatório de saúde que encontra senhas fracas e reutilizadas, calculado no dispositivo
- Cada item ganha sua própria chave, com forma e cor próprias, para ser fácil de reconhecer na lista

**Gerador**

- Senhas aleatórias (4–64 caracteres), frases secretas (3–8 palavras) e PINs (4–12 dígitos)

**Preenchimento automático**

- Extensão de provedor de credenciais no iOS e serviço de preenchimento automático no Android, ambos com sua própria tela de desbloqueio
- Os códigos de verificação podem ser preenchidos no iOS 18 e posterior, ou copiados quando uma senha é preenchida

**Sincronização entre seus dispositivos**

- Sincronização do cofre pela rede local, sem servidor no meio
- Emparelhe lendo um código QR ou, entre dois computadores, comparando um número de 6 dígitos
- Quando o mesmo item foi alterado em dois dispositivos, as duas versões são mantidas e você escolhe
- A primeira mesclagem pode ser desfeita durante 7 dias
- Sincronização opcional da Área de Transferência, definida em cada dispositivo

**Backup, importação e exportação**

- Backups criptografados automáticos em uma pasta à sua escolha e, no celular, também no iCloud Drive ou no Google Drive
- Importação do Bitwarden (CSV, JSON e JSON protegido por senha), 1Password (CSV e 1PUX), KeePass e KeePassXC (KDBX, XML e CSV), LastPass, Dashlane, Enpass, Chrome, Edge, Firefox e Safari
- Exportação para um backup criptografado ou, após um aviso, para CSV ou JSON em texto simples

**Em todo lugar**

- 14 idiomas: alemão, árabe, chinês (simplificado e tradicional), coreano, espanhol, francês, inglês, italiano, japonês, português, russo, turco e vietnamita
- Aparência clara e escura, e um layout de duas páginas para o iPhone Duo e as janelas no computador

## Plataformas

| Plataforma | Situação | Preenchimento automático | Desbloqueio biométrico | Backup na nuvem | Sincronização na rede local |
|---|---|---|---|---|---|
| iPhone (iOS 15.5+) | Disponível na [App Store](https://apps.apple.com/app/id6848472509) | Sim | Face ID, Touch ID | iCloud Drive, Google Drive | Sim |
| Android 10+ | Funciona; ainda não está em nenhuma loja | Sim | Sim | Google Drive | Sim |
| macOS 12+ | Funciona; ainda não foi lançado | Não | Touch ID | Não | Sim |
| Windows | Em desenvolvimento | Não | Não verificado | Não | Sim |
| Linux | Em desenvolvimento | Não | Não | Não | Sim |

- No macOS há também uma janela rápida na barra de menus com um atalho global, e o cofre é bloqueado quando o Mac entra em repouso.
- As versões para Windows e Linux são verificadas por testes de interface automatizados no GitHub Actions. Elas ainda não têm ícone na bandeja, atalho global nem instalador. O emparelhamento entre dois apps no mesmo sistema já foi testado ali; a sincronização com um celular ou Mac de verdade ainda não.
- No Linux, o app não abre sem a libsecret. Instale-a antes: `sudo apt install libsecret-1-0` no Debian e no Ubuntu, `sudo dnf install libsecret` no Fedora, `sudo pacman -S libsecret` no Arch.
- No Linux, a sincronização precisa de um chaveiro do sistema (GNOME Keyring ou KWallet) e do Avahi para encontrar dispositivos.

## Capturas de tela

As imagens são geradas a partir do próprio código de interface do app, com dados fictícios.

### Celular

| Cofre | Item | Editar | Gerador | Relatório de saúde |
|:---:|:---:|:---:|:---:|:---:|
| <img src="../../docs/screenshots/pt-BR/phone-vault.webp" width="180" alt="Cofre"> | <img src="../../docs/screenshots/pt-BR/phone-detail.webp" width="180" alt="Item"> | <img src="../../docs/screenshots/pt-BR/phone-edit.webp" width="180" alt="Editar"> | <img src="../../docs/screenshots/pt-BR/phone-generator.webp" width="180" alt="Gerador"> | <img src="../../docs/screenshots/pt-BR/phone-health.webp" width="180" alt="Relatório de saúde"> |
| **Ajustes** | **Dispositivos e sincronização** | **Backup** | **Tela de bloqueio** | **Aparência escura** |
| <img src="../../docs/screenshots/pt-BR/phone-settings.webp" width="180" alt="Ajustes"> | <img src="../../docs/screenshots/pt-BR/phone-sync.webp" width="180" alt="Dispositivos e sincronização"> | <img src="../../docs/screenshots/pt-BR/phone-backup.webp" width="180" alt="Backup"> | <img src="../../docs/screenshots/pt-BR/phone-lock.webp" width="180" alt="Tela de bloqueio"> | <img src="../../docs/screenshots/pt-BR/phone-dark.webp" width="180" alt="Aparência escura"> |

### Computador

| | |
|:---:|:---:|
| <img src="../../docs/screenshots/pt-BR/desktop-lock.webp" alt="Tela de bloqueio"><br>Tela de bloqueio | <img src="../../docs/screenshots/pt-BR/desktop-edit.webp" alt="Editar"><br>Editar |
| <img src="../../docs/screenshots/pt-BR/desktop-generator.webp" alt="Gerador"><br>Gerador | <img src="../../docs/screenshots/pt-BR/desktop-health.webp" alt="Relatório de saúde"><br>Relatório de saúde |
| <img src="../../docs/screenshots/pt-BR/desktop-sync.webp" alt="Dispositivos e sincronização"><br>Dispositivos e sincronização | <img src="../../docs/screenshots/pt-BR/desktop-settings.webp" alt="Ajustes"><br>Ajustes |
| <img src="../../docs/screenshots/pt-BR/desktop-backup.webp" alt="Backup"><br>Backup | <img src="../../docs/screenshots/pt-BR/desktop-restore.webp" alt="Restaurar de um backup"><br>Restaurar de um backup |
| <img src="../../docs/screenshots/pt-BR/desktop-dark.webp" alt="Aparência escura"><br>Aparência escura | |

## Projeto de segurança

O Keystow não passou por auditoria de terceiros. Esta seção descreve o que o código faz hoje; revisões são bem-vindas.

### Senha mestra e chaves

- A senha mestra nunca é armazenada nem enviada a lugar algum. Se você a esquecer, ninguém poderá recuperar o cofre.
- O PBKDF2-HMAC-SHA256, com 600.000 iterações e um salt aleatório de 16 bytes, transforma a senha mestra em uma chave mestra. Em seguida, o HKDF-SHA256 deriva duas chaves separadas de 256 bits: uma para o banco de dados e outra para o conteúdo dos itens. Veja [`key_derivation.dart`](../../lib/core/crypto/key_derivation.dart).
- Após 5 tentativas erradas seguidas, o app faz você esperar antes de cada nova tentativa: 30 segundos, depois 1, 5 e 15 minutos. A extensão de preenchimento automático do iOS usa o mesmo contador.

### Dados armazenados

- Todo o banco de dados é criptografado com o [SQLCipher](https://www.zetetic.net/sqlcipher/). O app se recusa a criar um cofre se a biblioteca SQLite carregada não for o SQLCipher, e um cofre criptografado não pode ser aberto sem ele.
- O conteúdo dos itens (senhas, chaves dos códigos de verificação, números de cartão, notas etc.) é criptografado uma segunda vez com AES-256-GCM e um nonce aleatório a cada gravação. Os títulos, o subtítulo mostrado na lista (como o nome de usuário) e os nomes das categorias têm apenas a camada do SQLCipher. Veja [`field_encryptor.dart`](../../lib/core/crypto/field_encryptor.dart).
- Duas coisas ficam fora do banco de dados criptografado: as imagens dos ícones personalizados, como arquivos comuns na pasta privada do app; e, se você ativar o preenchimento automático do iOS, o site e o nome de usuário de cada login, que o iOS guarda para mostrar sugestões acima do teclado. Nenhuma das duas contém senhas.
- Com o desbloqueio biométrico ativado, as chaves de desbloqueio ficam no armazenamento seguro do sistema (Keychain ou Keystore). Ele fica desativado até você ativá-lo.

### Enquanto o app está aberto

- O cofre é bloqueado quando você sai do app ou para de usá-lo, após 30 segundos por padrão. O tempo pode ser alterado ou desativado. Ao bloquear, as chaves são apagadas da memória, até onde o Dart permite.
- Uma senha copiada é apagada da Área de Transferência após 30 segundos e é marcada como confidencial, para que históricos e áreas de transferência na nuvem a ignorem quando o sistema oferece esse recurso.
- O Android bloqueia capturas de tela por padrão. O iOS oculta o conteúdo no seletor de apps.

### Sincronização na rede local

- Toda conexão usa o [protocolo Noise](https://noiseprotocol.org/) com Curve25519, ChaCha20-Poly1305 e SHA-256. A implementação está em [`noise.dart`](../../lib/features/sync/transport/noise.dart) e é testada com vetores de teste publicados.
- O emparelhamento por código QR usa o handshake `XKpsk3`; o código contém a chave pública do outro dispositivo e um segredo de uso único. Dois computadores usam `XX`, e você compara um número de 6 dígitos nas duas telas.
- As conexões seguintes usam `IK`: cada lado já conhece a chave pública do outro, e dispositivos não emparelhados são recusados.
- Os dispositivos só sincronizam enquanto os dois cofres estão desbloqueados. Em um computador, a sincronização da Área de Transferência continua quando só o cofre está bloqueado e para enquanto a tela de bloqueio do sistema está ativa.

### Backups

- Um arquivo `.pvbak` é um ZIP que contém o salt da derivação de chaves e um bloco de dados AES-256-GCM com seus itens, categorias e ícones personalizados. Ele é criptografado antes de sair do app e abre com a senha mestra que você usava quando ele foi criado.
- Os backups automáticos mantêm os 3 arquivos mais recentes, mais um para cada um dos últimos 7 dias que tenham backup.
- O login do Google só é usado para fazer backup no Google Drive ou restaurar a partir dele.

Para relatar uma vulnerabilidade, siga o [SECURITY.md](../../SECURITY.md) e não abra uma issue pública.

## Compilar a partir do código-fonte

Você precisa do [Flutter](https://docs.flutter.dev/get-started/install) 3.44.9, a única versão com a qual este projeto é testado. Com o [fvm](https://fvm.app/), execute `fvm use 3.44.9` e coloque `fvm` antes dos comandos abaixo.

```bash
flutter pub get
```

### iOS e macOS

Você precisa do Xcode e do CocoaPods. Os plugins são vinculados pelo CocoaPods, portanto desative o Swift Package Manager nestas compilações:

```bash
export FLUTTER_SWIFT_PACKAGE_MANAGER=false
flutter build ios --simulator --debug
```

A versão para o simulador não precisa de assinatura. Para o macOS e para um iPhone de verdade, você precisa da sua própria equipe Apple Developer:

1. Copie `Signing.example.xcconfig` para `Signing.local.xcconfig` e preencha seu Team ID. O Git ignora esse arquivo.
2. Substitua o bundle ID pelo seu: `com.asen.password` no iOS e no Android, e o que está em `macos/Runner/Configs/AppInfo.xcconfig` no macOS. No iOS, substitua também o App Group e o contêiner do iCloud. É o App Group que permite à extensão de preenchimento automático ler o cofre.
3. Para o backup no Google Drive, crie seu próprio cliente OAuth e substitua `GIDClientID` e o esquema de URL correspondente em `ios/Runner/Info.plist`.

Depois, compile para o macOS:

```bash
flutter build macos --debug
```

A versão de depuração se chama “Keystow Dev” e mantém seus dados separados dos do app lançado.

### Android

```bash
flutter build apk --release
```

Sem `android/key.properties`, as versões de lançamento são assinadas com a chave de depuração. O backup no Google Drive precisa de um cliente OAuth registrado para o seu nome de pacote e certificado de assinatura. Defina `KEYSTOW_DEV=1` para compilar uma cópia com o ID `com.asen.password.dev`, que pode ser instalada ao lado da normal.

### Windows

Você precisa do Visual Studio com a carga de trabalho “Desenvolvimento para desktop com C++”.

```bash
flutter build windows --release
```

### Linux

```bash
sudo apt-get install clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev libsecret-1-dev libssl-dev libstdc++-12-dev
flutter build linux --release
```

Uma compilação só funciona em sistemas com a mesma glibc ou uma mais nova. Por isso, a CI compila no Ubuntu 22.04.

## Executar os testes

```bash
flutter analyze lib test integration_test tool/ui_test
flutter test
```

A execução completa tem mais de 2.000 testes e leva alguns minutos. No Linux, instale antes o `libsqlite3-dev`.

O `integration_test/` roda em um dispositivo ou simulador e verifica, entre outras coisas, se o banco de dados está realmente criptografado. **Ele apaga o cofre do app em que é executado**, então use-o somente com uma instalação de teste. O `tool/ui_test/` controla o app de computador com entradas reais de mouse e teclado; os workflows em `.github/workflows/` mostram como iniciá-lo.

## Estrutura do projeto

```text
lib/
  core/        criptografia, banco de dados, bloqueio, tema, rotas, estrutura para computador
  features/
    auth/        primeira configuração, desbloqueio
    vault/       itens, lixeira, relatório de saúde, busca
    categories/  categorias
    generator/   senhas, frases secretas, PINs
    sync/        emparelhamento, canal criptografado, mesclagem, Área de Transferência
    settings/    ajustes, backup, importação e exportação
  l10n/        textos em 14 idiomas
packages/
  lan_discovery/  encontra dispositivos na rede local
ios/AutofillExtension/  extensão de preenchimento automático do iOS (Swift)
android/app/src/main/kotlin/…/autofill/  serviço de preenchimento automático do Android (Kotlin)
macos/Runner/  barra de menus, janela rápida, atalho global (Swift)
test/          testes de unidade e de widgets; as chaves e senhas em test/fixtures são dados de teste públicos
integration_test/  testes executados em um dispositivo
tool/          scripts para ícones, fontes, traduções e testes de interface no computador
```

Os comentários do código são escritos em chinês.

## Privacidade e feedback

- [Política de privacidade](https://senjanson.github.io/keystow-support/privacy.html)
- Perguntas, bugs e ideias: [issues do keystow-support](https://github.com/senjanson/keystow-support/issues). Não inclua senhas reais, arquivos de backup nem dados pessoais.
- Problemas de segurança: [SECURITY.md](../../SECURITY.md)

## Licença

O Keystow é distribuído sob a [Licença Pública Geral GNU v3.0](../../LICENSE). Você pode usar, estudar, modificar e compartilhar; se distribuir uma versão modificada, deve publicar o código-fonte dela sob a mesma licença. O material listado abaixo tem seus próprios termos e não é coberto por esta licença.

## Material de terceiros e marcas

**Ícones de marcas.** `assets/icons/brands/` contém os logotipos de sites e apps, usados apenas para que você reconheça seus próprios itens. Esses nomes e logotipos são marcas de seus proprietários. Eles não são cobertos pela GPL, e o Keystow não é afiliado, aprovado nem patrocinado por nenhuma dessas empresas. Se você é dono de uma dessas marcas e quer que ela seja removida ou alterada, [abra uma issue](https://github.com/senjanson/keystow-support/issues) e cuidaremos disso.

**Fontes.** Figtree, Geologica, JetBrains Mono, Rubik e Noto Sans SC, TC, JP e KR, sob a SIL Open Font License 1.1. Alguns arquivos são subconjuntos e foram renomeados. Os textos das licenças estão em [`assets/fonts/licenses/`](../../assets/fonts/licenses/).

**Lista de palavras.** O gerador de frases secretas usa a [EFF Large Wordlist](https://www.eff.org/dice), © Electronic Frontier Foundation, sob [CC BY 3.0 US](https://creativecommons.org/licenses/by/3.0/us/). Quatro palavras com hífen foram removidas.

**SQLCipher.** © Zetetic LLC, sob uma licença no estilo BSD.

**Dados de teste.** Os exemplos do KeePass em `test/fixtures/kdbx/` vêm do kdbxweb, sob a [licença MIT](../../test/fixtures/kdbx/LICENSE).

Os pacotes Dart e Flutter mantêm suas próprias licenças. O app lista todas em Ajustes → Sobre → Licenças de código aberto.
