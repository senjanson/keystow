<div align="center">

<img src="../../assets/icon/app_icon.png" width="112" alt="Keystow">

# Keystow

**Çevrimdışı çalışan bir parola yöneticisi. Kasanız şifreli olarak yalnızca kendi aygıtlarınızda durur.**

[English](../../README.md) · [简体中文](../../README.zh-CN.md) · [繁體中文](README.zh-Hant.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Italiano](README.it.md) · [Português (Brasil)](README.pt-BR.md) · Türkçe · [Русский](README.ru.md) · [Tiếng Việt](README.vi.md) · [العربية](README.ar.md)

*Bu belge bir çeviridir. Farklılık olması durumunda [İngilizce sürüm](../../README.md) geçerlidir.*

[App Store (iPhone)](https://apps.apple.com/app/id6848472509) ·
[Gizlilik politikası](https://senjanson.github.io/keystow-support/privacy.html) ·
[Geri bildirim](https://github.com/senjanson/keystow-support/issues) ·
[Güvenlik](../../SECURITY.md)

</div>

<img src="../../docs/screenshots/tr/desktop-vault.webp" alt="Masaüstünde Keystow: solda öğe listesi, sağda doğrulama koduyla birlikte bir giriş">

## Hakkında

Keystow; girişleri, kartları, kimlikleri ve güvenli notları aygıtınızdaki şifreli bir veritabanında saklar. Hesap açmanız gerekmez ve bir Keystow sunucusu yoktur. Birden çok aygıt kullanıyorsanız aygıtlar yerel ağınız üzerinden doğrudan birbirleriyle eşzamanlanır. Başka bir yerde de kopya bulundurmak isterseniz Keystow, şifreli yedekleri kendi iCloud Drive’ınıza veya Google Drive’ınıza yazabilir.

Uygulama Flutter ile yazılmıştır; otomatik doldurma, macOS hızlı paneli ve yerel ağda aygıt bulma için yerel (native) kod kullanır.

## Konular

- [Hakkında](#hakkında)
- [Özellikler](#özellikler)
- [Platformlar](#platformlar)
- [Ekran görüntüleri](#ekran-görüntüleri)
- [Güvenlik tasarımı](#güvenlik-tasarımı)
- [Kaynaktan derleme](#kaynaktan-derleme)
- [Testleri çalıştırma](#testleri-çalıştırma)
- [Proje yapısı](#proje-yapısı)
- [Gizlilik ve geri bildirim](#gizlilik-ve-geri-bildirim)
- [Lisans](#lisans)
- [Üçüncü taraf malzemeler ve ticari markalar](#üçüncü-taraf-malzemeler-ve-ticari-markalar)

## Özellikler

**Kasa**

- Girişler, kartlar, kimlikler ve güvenli notlar; kategoriler, favoriler, notlar ve özel alanlarla birlikte
- İki faktörlü kimlik doğrulama (TOTP) kodları girişin yanında durur; QR kodu tarayarak, görüntü seçerek veya anahtarı yazarak ekleyebilirsiniz
- Her giriş için parola geçmişi ve 30 gün sonra kendiliğinden boşalan bir çöp kutusu
- Zayıf ve tekrar kullanılan parolaları bulan sağlık raporu; hesaplama aygıtta yapılır
- Her öğenin kendine özgü şekli ve rengi olan bir anahtarı vardır, böylece listede kolayca fark edilir

**Oluşturucu**

- Rastgele parolalar (4–64 karakter), parola öbekleri (3–8 sözcük) ve PIN’ler (4–12 rakam)

**Otomatik Doldurma**

- iOS kimlik bilgisi sağlayıcı genişletmesi ve Android otomatik doldurma hizmeti; ikisinin de kendi kilit açma ekranı vardır
- Doğrulama kodları iOS 18 ve sonrasında doldurulabilir veya bir parola doldurulurken kopyalanabilir

**Aygıtlarınız arasında eşzamanlama**

- Kasa, arada sunucu olmadan yerel ağ üzerinden eşzamanlanır
- QR kodu tarayarak veya iki bilgisayar arasında 6 haneli bir sayıyı karşılaştırarak eşleyin
- Aynı öğe iki aygıtta da değiştirildiyse iki sürüm de saklanır ve seçimi siz yaparsınız
- İlk birleştirme 7 gün içinde geri alınabilir
- İsteğe bağlı pano eşzamanlama; her aygıtta ayrı ayarlanır

**Yedekleme, içe ve dışa aktarma**

- Seçtiğiniz klasöre otomatik şifreli yedekler; telefonda ayrıca iCloud Drive veya Google Drive’a yedekleme
- Bitwarden (CSV, JSON ve parola korumalı JSON), 1Password (CSV ve 1PUX), KeePass ve KeePassXC (KDBX, XML ve CSV), LastPass, Dashlane, Enpass, Chrome, Edge, Firefox ve Safari’den içe aktarma
- Şifreli yedek olarak veya bir uyarıdan sonra düz metin CSV ya da JSON olarak dışa aktarma

**Her yerde**

- 14 dil: Almanca, Arapça, Çince (Basitleştirilmiş ve Geleneksel), Fransızca, İngilizce, İspanyolca, İtalyanca, Japonca, Korece, Portekizce, Rusça, Türkçe ve Vietnamca
- Açık ve koyu görünüm; iPhone Duo ve masaüstü pencereleri için iki sayfalı yerleşim

## Platformlar

| Platform | Durum | Otomatik Doldurma | Biyometrik kilit açma | Bulut yedekleme | Yerel ağda eşzamanlama |
|---|---|---|---|---|---|
| iPhone (iOS 15.5+) | [App Store’da](https://apps.apple.com/app/id6848472509) yayında | Var | Face ID, Touch ID | iCloud Drive, Google Drive | Var |
| Android 10+ | Çalışıyor; henüz hiçbir mağazada yok | Var | Var | Google Drive | Var |
| macOS 12+ | Çalışıyor; henüz yayımlanmadı | Yok | Touch ID | Yok | Var |
| Windows | Geliştiriliyor | Yok | Doğrulanmadı | Yok | Var |
| Linux | Geliştiriliyor | Yok | Yok | Yok | Var |

- macOS’te ayrıca genel bir kestirmeyle açılan menü çubuğu hızlı paneli vardır ve Mac uyku durumuna geçtiğinde kasa kilitlenir.
- Windows ve Linux sürümleri GitHub Actions üzerindeki otomatik arayüz testleriyle denetlenir. Henüz tepsi simgeleri, genel kestirmeleri ve yükleyicileri yoktur. Aynı sistemdeki iki uygulamanın eşlenmesi orada test edildi; gerçek bir telefon veya Mac ile eşzamanlama henüz test edilmedi.
- Linux’ta libsecret olmadan uygulama açılmaz. Önce yükleyin: Debian ve Ubuntu’da `sudo apt install libsecret-1-0`, Fedora’da `sudo dnf install libsecret`, Arch’ta `sudo pacman -S libsecret`.
- Linux’ta eşzamanlama için bir sistem anahtarlığı (GNOME Keyring veya KWallet) ve aygıt bulma için Avahi gerekir.

## Ekran görüntüleri

Ekran görüntüleri, uygulamanın kendi arayüz kodundan uydurma verilerle üretilmiştir.

### Telefon

| Kasa | Öğe | Düzenle | Oluşturucu | Sağlık raporu |
|:---:|:---:|:---:|:---:|:---:|
| <img src="../../docs/screenshots/tr/phone-vault.webp" width="180" alt="Kasa"> | <img src="../../docs/screenshots/tr/phone-detail.webp" width="180" alt="Öğe"> | <img src="../../docs/screenshots/tr/phone-edit.webp" width="180" alt="Düzenle"> | <img src="../../docs/screenshots/tr/phone-generator.webp" width="180" alt="Oluşturucu"> | <img src="../../docs/screenshots/tr/phone-health.webp" width="180" alt="Sağlık raporu"> |
| **Ayarlar** | **Aygıtlar ve eşzamanlama** | **Yedekleme** | **Kilit ekranı** | **Koyu görünüm** |
| <img src="../../docs/screenshots/tr/phone-settings.webp" width="180" alt="Ayarlar"> | <img src="../../docs/screenshots/tr/phone-sync.webp" width="180" alt="Aygıtlar ve eşzamanlama"> | <img src="../../docs/screenshots/tr/phone-backup.webp" width="180" alt="Yedekleme"> | <img src="../../docs/screenshots/tr/phone-lock.webp" width="180" alt="Kilit ekranı"> | <img src="../../docs/screenshots/tr/phone-dark.webp" width="180" alt="Koyu görünüm"> |

### Masaüstü

| | |
|:---:|:---:|
| <img src="../../docs/screenshots/tr/desktop-lock.webp" alt="Kilit ekranı"><br>Kilit ekranı | <img src="../../docs/screenshots/tr/desktop-edit.webp" alt="Düzenle"><br>Düzenle |
| <img src="../../docs/screenshots/tr/desktop-generator.webp" alt="Oluşturucu"><br>Oluşturucu | <img src="../../docs/screenshots/tr/desktop-health.webp" alt="Sağlık raporu"><br>Sağlık raporu |
| <img src="../../docs/screenshots/tr/desktop-sync.webp" alt="Aygıtlar ve eşzamanlama"><br>Aygıtlar ve eşzamanlama | <img src="../../docs/screenshots/tr/desktop-settings.webp" alt="Ayarlar"><br>Ayarlar |
| <img src="../../docs/screenshots/tr/desktop-backup.webp" alt="Yedekleme"><br>Yedekleme | <img src="../../docs/screenshots/tr/desktop-restore.webp" alt="Yedekten geri yükle"><br>Yedekten geri yükle |
| <img src="../../docs/screenshots/tr/desktop-dark.webp" alt="Koyu görünüm"><br>Koyu görünüm | |

## Güvenlik tasarımı

Keystow üçüncü bir tarafça denetlenmemiştir. Bu bölüm kodun bugün ne yaptığını anlatır; incelemelere açığız.

### Ana parola ve anahtarlar

- Ana parola hiçbir zaman saklanmaz ve hiçbir yere gönderilmez. Unutursanız kasayı kimse kurtaramaz.
- PBKDF2-HMAC-SHA256, 600.000 yineleme ve 16 baytlık rastgele bir tuz ile ana paroladan bir ana anahtar üretir. HKDF-SHA256 daha sonra bundan 256 bitlik iki ayrı anahtar türetir: biri veritabanı, biri öğe içerikleri için. Bkz. [`key_derivation.dart`](../../lib/core/crypto/key_derivation.dart).
- Art arda 5 yanlış denemeden sonra uygulama her yeni denemeden önce sizi bekletir: önce 30 saniye, sonra 1, 5 ve 15 dakika. iOS Otomatik Doldurma genişletmesi aynı sayacı kullanır.

### Saklanan veriler

- Veritabanının tamamı [SQLCipher](https://www.zetetic.net/sqlcipher/) ile şifrelenir. Yüklenen SQLite kitaplığı SQLCipher değilse uygulama kasa oluşturmayı reddeder; şifreli bir kasa da SQLCipher olmadan açılamaz.
- Öğe içerikleri (parolalar, doğrulama kodu anahtarları, kart numaraları, notlar vb.) her yazmada rastgele bir nonce kullanılarak AES-256-GCM ile ikinci kez şifrelenir. Başlıklar, listede görünen alt başlık (kullanıcı adı gibi) ve kategori adları yalnızca SQLCipher katmanıyla korunur. Bkz. [`field_encryptor.dart`](../../lib/core/crypto/field_encryptor.dart).
- Şifreli veritabanının dışında iki şey saklanır: uygulamanın özel klasöründe sıradan dosyalar olarak duran özel simge görüntüleri ve iOS Otomatik Doldurma’yı açarsanız, iOS’in klavyenin üstünde öneri göstermek için tuttuğu, her girişin web sitesi ile kullanıcı adı. İkisi de parola içermez.
- Biyometrik kilit açma etkinken kilit açma anahtarları sistemin güvenli deposunda (Keychain veya Keystore) tutulur. Siz açana kadar kapalıdır.

### Uygulama açıkken

- Uygulamadan çıktığınızda veya kullanmayı bıraktığınızda kasa kilitlenir; varsayılan süre 30 saniyedir. Süre değiştirilebilir veya kapatılabilir. Kilitlenirken anahtarlar, Dart’ın izin verdiği ölçüde bellekten silinir.
- Kopyalanan bir parola 30 saniye sonra panodan silinir. Ayrıca hassas olarak işaretlenir; böylece bunu destekleyen sistemlerde pano geçmişi ve bulut panoları onu atlar.
- Android ekran görüntülerini varsayılan olarak engeller. iOS, uygulama değiştiricide içeriği gizler.

### Yerel ağda eşzamanlama

- Her bağlantı Curve25519, ChaCha20-Poly1305 ve SHA-256 ile [Noise protokolünü](https://noiseprotocol.org/) kullanır. Uygulaması [`noise.dart`](../../lib/features/sync/transport/noise.dart) dosyasındadır ve yayımlanmış test vektörleriyle sınanır.
- QR koduyla eşleme `XKpsk3` el sıkışmasını kullanır; kodda diğer aygıtın açık anahtarı ve tek kullanımlık bir gizli değer bulunur. İki bilgisayar `XX` kullanır ve siz iki ekrandaki 6 haneli sayıyı karşılaştırırsınız.
- Sonraki bağlantılar `IK` kullanır: iki taraf da diğerinin açık anahtarını zaten bilir ve eşlenmemiş aygıtlar reddedilir.
- Aygıtlar yalnızca iki kasanın da kilidi açıkken eşzamanlanır. Bilgisayarda yalnızca kasa kilitliyken pano eşzamanlama sürer; sistemin kilit ekranı açıkken durur.

### Yedekler

- `.pvbak` dosyası, anahtar türetme tuzunu ve öğelerinizi, kategorilerinizi ve özel simgelerinizi içeren tek bir AES-256-GCM veri bloğunu barındıran bir ZIP’tir. Uygulamadan çıkmadan önce şifrelenir ve oluşturulduğu sıradaki ana parolanızla açılır.
- Otomatik yedekleme en yeni 3 dosyayı, ayrıca yedeği bulunan son 7 günün her biri için birer dosyayı saklar.
- Google ile giriş yalnızca Google Drive’a yedeklerken veya oradan geri yüklerken kullanılır.

Güvenlik açığı bildirmek için lütfen [SECURITY.md](../../SECURITY.md) dosyasını izleyin ve herkese açık bir issue açmayın.

## Kaynaktan derleme

[Flutter](https://docs.flutter.dev/get-started/install) 3.44.9 gerekir; bu proje yalnızca bu sürümle test edilir. [fvm](https://fvm.app/) kullanıyorsanız `fvm use 3.44.9` komutunu çalıştırın ve aşağıdaki komutların başına `fvm` ekleyin.

```bash
flutter pub get
```

### iOS ve macOS

Xcode ve CocoaPods gerekir. Eklentiler CocoaPods ile bağlanır; bu nedenle bu derlemelerde Swift Package Manager’ı kapatın:

```bash
export FLUTTER_SWIFT_PACKAGE_MANAGER=false
flutter build ios --simulator --debug
```

Simülatör derlemesi imza gerektirmez. macOS ve gerçek bir iPhone için kendi Apple Developer ekibiniz gerekir:

1. `Signing.example.xcconfig` dosyasını `Signing.local.xcconfig` adıyla kopyalayın ve Team ID’nizi yazın. Git bu dosyayı yok sayar.
2. Bundle ID’yi kendinizinkiyle değiştirin: iOS ve Android’de `com.asen.password`, macOS’te `macos/Runner/Configs/AppInfo.xcconfig` dosyasındaki değer. iOS’te App Group’u ve iCloud kapsayıcısını da değiştirin. Otomatik Doldurma genişletmesinin kasayı okumasını sağlayan App Group’tur.
3. Google Drive yedeklemesi için kendi OAuth istemcinizi oluşturun ve `ios/Runner/Info.plist` içindeki `GIDClientID` değerini ve karşılık gelen URL şemasını değiştirin.

Ardından macOS için derleyin:

```bash
flutter build macos --debug
```

Hata ayıklama derlemesinin adı “Keystow Dev”dir ve verilerini yayımlanan uygulamadan ayrı tutar.

### Android

```bash
flutter build apk --release
```

`android/key.properties` yoksa yayın derlemeleri hata ayıklama anahtarıyla imzalanır. Google Drive yedeklemesi için paket adınız ve imzalama sertifikanızla kaydedilmiş bir OAuth istemcisi gerekir. `KEYSTOW_DEV=1` ayarlarsanız kimliği `com.asen.password.dev` olan ve normal sürümün yanına yüklenebilen bir kopya derlenir.

### Windows

“C++ ile masaüstü geliştirme” iş yükünü içeren Visual Studio gerekir.

```bash
flutter build windows --release
```

### Linux

```bash
sudo apt-get install clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev libsecret-1-dev libssl-dev libstdc++-12-dev
flutter build linux --release
```

Derlenen uygulama yalnızca glibc sürümü aynı veya daha yeni olan sistemlerde çalışır. CI bu yüzden Ubuntu 22.04 üzerinde derler.

## Testleri çalıştırma

```bash
flutter analyze lib test integration_test tool/ui_test
flutter test
```

Tam çalıştırmada 2.000’den fazla test vardır ve birkaç dakika sürer. Linux’ta önce `libsqlite3-dev` paketini yükleyin.

`integration_test/` bir aygıtta veya simülatörde çalışır ve başka şeylerin yanı sıra veritabanının gerçekten şifreli olduğunu denetler. **Çalıştığı uygulamanın kasasını siler**; bu yüzden yalnızca test amaçlı bir kurulumda kullanın. `tool/ui_test/` masaüstü uygulamasını gerçek fare ve klavye girişiyle yönetir; nasıl başlatıldığını `.github/workflows/` içindeki iş akışlarında görebilirsiniz.

## Proje yapısı

```text
lib/
  core/        şifreleme, veritabanı, kilitleme, tema, yönlendirme, masaüstü kabuğu
  features/
    auth/        ilk kurulum, kilit açma
    vault/       öğeler, çöp kutusu, sağlık raporu, arama
    categories/  kategoriler
    generator/   parolalar, parola öbekleri, PIN’ler
    sync/        eşleme, şifreli kanal, birleştirme, pano
    settings/    ayarlar, yedekleme, içe ve dışa aktarma
  l10n/        14 dildeki metinler
packages/
  lan_discovery/  yerel ağdaki aygıtları bulur
ios/AutofillExtension/  iOS Otomatik Doldurma genişletmesi (Swift)
android/app/src/main/kotlin/…/autofill/  Android otomatik doldurma hizmeti (Kotlin)
macos/Runner/  menü çubuğu, hızlı panel, genel kestirme (Swift)
test/          birim ve widget testleri; test/fixtures içindeki anahtarlar ve parolalar herkese açık test verileridir
integration_test/  bir aygıtta çalışan testler
tool/          simgeler, yazı tipleri, çeviriler ve masaüstü arayüz testleri için betikler
```

Kod içindeki yorumlar Çincedir.

## Gizlilik ve geri bildirim

- [Gizlilik politikası](https://senjanson.github.io/keystow-support/privacy.html)
- Sorular, hatalar ve fikirler: [keystow-support issue’ları](https://github.com/senjanson/keystow-support/issues). Lütfen gerçek parolalar, yedek dosyaları ve kişisel veriler paylaşmayın.
- Güvenlik sorunları: [SECURITY.md](../../SECURITY.md)

## Lisans

Keystow, [GNU Genel Kamu Lisansı v3.0](../../LICENSE) ile yayımlanır. Kullanabilir, inceleyebilir, değiştirebilir ve paylaşabilirsiniz; değiştirilmiş bir sürüm dağıtırsanız kaynak kodunu aynı lisansla yayımlamanız gerekir. Aşağıda sayılan malzemelerin kendi koşulları vardır ve bu lisansın kapsamında değildir.

## Üçüncü taraf malzemeler ve ticari markalar

**Marka simgeleri.** `assets/icons/brands/` web sitelerinin ve uygulamaların logolarını içerir; bunlar yalnızca kendi öğelerinizi tanıyabilmeniz için kullanılır. Bu adlar ve logolar sahiplerinin ticari markalarıdır. GPL kapsamında değildirler ve Keystow’un bu şirketlerin hiçbiriyle bağlantısı, onayı veya sponsorluğu yoktur. Bu markalardan birinin sahibiyseniz ve kaldırılmasını ya da değiştirilmesini istiyorsanız lütfen [bir issue açın](https://github.com/senjanson/keystow-support/issues); ilgileneceğiz.

**Yazı tipleri.** Figtree, Geologica, JetBrains Mono, Rubik ve Noto Sans SC, TC, JP ve KR; SIL Open Font License 1.1 ile. Bazı dosyalar alt kümedir ve yeniden adlandırılmıştır. Lisans metinleri [`assets/fonts/licenses/`](../../assets/fonts/licenses/) içindedir.

**Sözcük listesi.** Parola öbeği oluşturucu, [CC BY 3.0 US](https://creativecommons.org/licenses/by/3.0/us/) lisanslı [EFF Large Wordlist](https://www.eff.org/dice) listesini kullanır, © Electronic Frontier Foundation. Kısa çizgi içeren dört sözcük çıkarılmıştır.

**SQLCipher.** © Zetetic LLC, BSD tarzı bir lisansla.

**Test verileri.** `test/fixtures/kdbx/` içindeki KeePass örnekleri kdbxweb’den alınmıştır ve [MIT lisanslıdır](../../test/fixtures/kdbx/LICENSE).

Dart ve Flutter paketleri kendi lisanslarını korur. Uygulama hepsini Ayarlar → Hakkında → Açık kaynak lisansları bölümünde listeler.
