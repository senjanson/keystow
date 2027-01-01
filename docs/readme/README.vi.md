<div align="center">

<img src="../../assets/icon/app_icon.png" width="112" alt="Keystow">

# Keystow

**Trình quản lý mật khẩu ngoại tuyến. Kho mật khẩu được mã hóa và chỉ nằm trên thiết bị của bạn.**

[English](../../README.md) · [简体中文](../../README.zh-CN.md) · [繁體中文](README.zh-Hant.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Italiano](README.it.md) · [Português (Brasil)](README.pt-BR.md) · [Türkçe](README.tr.md) · [Русский](README.ru.md) · Tiếng Việt · [العربية](README.ar.md)

*Tài liệu này là bản dịch. Nếu có khác biệt, [bản tiếng Anh](../../README.md) được ưu tiên.*

[App Store (iPhone)](https://apps.apple.com/app/id6848472509) ·
[Chính sách quyền riêng tư](https://senjanson.github.io/keystow-support/privacy.html) ·
[Phản hồi](https://github.com/senjanson/keystow-support/issues) ·
[Bảo mật](../../SECURITY.md)

</div>

<img src="../../docs/screenshots/vi/desktop-vault.webp" alt="Keystow trên máy tính: danh sách mục ở bên trái, một mục đăng nhập kèm mã xác minh ở bên phải">

## Giới thiệu

Keystow lưu thông tin đăng nhập, thẻ, danh tính và ghi chú bảo mật trong cơ sở dữ liệu được mã hóa trên thiết bị của bạn. Bạn không cần tạo tài khoản và cũng không có máy chủ Keystow. Nếu bạn dùng nhiều thiết bị, chúng đồng bộ trực tiếp với nhau qua mạng cục bộ. Nếu muốn có thêm bản sao ở nơi khác, Keystow có thể ghi bản sao lưu được mã hóa vào iCloud Drive hoặc Google Drive của chính bạn.

Ứng dụng được viết bằng Flutter, dùng mã gốc (native) cho tính năng tự động điền, cửa sổ nhanh trên macOS và việc tìm thiết bị trong mạng cục bộ.

## Mục lục

- [Giới thiệu](#giới-thiệu)
- [Tính năng](#tính-năng)
- [Nền tảng](#nền-tảng)
- [Ảnh chụp màn hình](#ảnh-chụp-màn-hình)
- [Thiết kế bảo mật](#thiết-kế-bảo-mật)
- [Biên dịch từ mã nguồn](#biên-dịch-từ-mã-nguồn)
- [Chạy kiểm thử](#chạy-kiểm-thử)
- [Cấu trúc dự án](#cấu-trúc-dự-án)
- [Quyền riêng tư và phản hồi](#quyền-riêng-tư-và-phản-hồi)
- [Giấy phép](#giấy-phép)
- [Tài liệu của bên thứ ba và nhãn hiệu](#tài-liệu-của-bên-thứ-ba-và-nhãn-hiệu)

## Tính năng

**Kho mật khẩu**

- Thông tin đăng nhập, thẻ, danh tính và ghi chú bảo mật, kèm danh mục, mục yêu thích, ghi chú và trường tùy chỉnh
- Mã xác thực hai yếu tố (TOTP) nằm ngay cạnh thông tin đăng nhập; thêm bằng cách quét mã QR, chọn ảnh hoặc nhập khóa
- Lịch sử mật khẩu cho từng mục đăng nhập và thùng rác tự dọn sau 30 ngày
- Báo cáo tình trạng giúp tìm mật khẩu yếu và mật khẩu dùng lại, được tính ngay trên thiết bị
- Mỗi mục có một chiếc chìa khóa riêng, khác nhau về hình dáng và màu sắc, nên dễ nhận ra trong danh sách

**Trình tạo**

- Mật khẩu ngẫu nhiên (4–64 ký tự), cụm mật khẩu (3–8 từ) và PIN (4–12 chữ số)

**Tự động điền**

- Tiện ích cung cấp thông tin đăng nhập trên iOS và dịch vụ tự động điền trên Android, mỗi bên có màn hình mở khóa riêng
- Mã xác minh có thể được điền trên iOS 18 trở lên, hoặc được sao chép khi điền mật khẩu

**Đồng bộ giữa các thiết bị của bạn**

- Đồng bộ kho mật khẩu qua mạng cục bộ, không có máy chủ ở giữa
- Ghép đôi bằng cách quét mã QR, hoặc so sánh một số có 6 chữ số giữa hai máy tính
- Khi cùng một mục bị sửa trên hai thiết bị, cả hai phiên bản đều được giữ lại và bạn chọn
- Lần gộp đầu tiên có thể hoàn tác trong 7 ngày
- Đồng bộ bảng nhớ tạm là tùy chọn, đặt riêng cho từng thiết bị

**Sao lưu, nhập và xuất**

- Tự động sao lưu có mã hóa vào thư mục bạn chọn; trên điện thoại còn có thể lưu vào iCloud Drive hoặc Google Drive
- Nhập từ Bitwarden (CSV, JSON và JSON được bảo vệ bằng mật khẩu), 1Password (CSV và 1PUX), KeePass và KeePassXC (KDBX, XML và CSV), LastPass, Dashlane, Enpass, Chrome, Edge, Firefox và Safari
- Xuất thành bản sao lưu được mã hóa, hoặc sau khi cảnh báo, xuất thành CSV hoặc JSON ở dạng văn bản thuần

**Trên mọi nền tảng**

- 14 ngôn ngữ: Ả Rập, Anh, Bồ Đào Nha, Đức, Hàn, Nga, Nhật, Pháp, Tây Ban Nha, Thổ Nhĩ Kỳ, Trung (giản thể và phồn thể), Việt và Ý
- Giao diện sáng và tối, cùng bố cục hai trang cho iPhone Duo và cửa sổ trên máy tính

## Nền tảng

| Nền tảng | Tình trạng | Tự động điền | Mở khóa bằng sinh trắc học | Sao lưu lên đám mây | Đồng bộ qua mạng cục bộ |
|---|---|---|---|---|---|
| iPhone (iOS 15.5+) | Đã có trên [App Store](https://apps.apple.com/app/id6848472509) | Có | Face ID, Touch ID | iCloud Drive, Google Drive | Có |
| Android 10+ | Dùng được; chưa có trên cửa hàng nào | Có | Có | Google Drive | Có |
| macOS 12+ | Dùng được; chưa phát hành | Không | Touch ID | Không | Có |
| Windows | Đang phát triển | Không | Chưa kiểm chứng | Không | Có |
| Linux | Đang phát triển | Không | Không | Không | Có |

- macOS còn có cửa sổ nhanh trên thanh menu với phím tắt toàn cục, và kho mật khẩu sẽ khóa khi máy Mac chuyển sang chế độ ngủ.
- Bản Windows và Linux được kiểm tra bằng kiểm thử giao diện tự động trên GitHub Actions. Chúng chưa có biểu tượng ở khay hệ thống, phím tắt toàn cục và trình cài đặt. Việc ghép đôi hai ứng dụng trên cùng một hệ thống đã được thử ở đó; việc đồng bộ với điện thoại hoặc máy Mac thật thì chưa.
- Trên Linux, ứng dụng không mở được nếu thiếu libsecret. Hãy cài đặt trước: `sudo apt install libsecret-1-0` trên Debian và Ubuntu, `sudo dnf install libsecret` trên Fedora, `sudo pacman -S libsecret` trên Arch.
- Trên Linux, tính năng đồng bộ cần chùm khóa hệ thống (GNOME Keyring hoặc KWallet) và Avahi để tìm thiết bị.

## Ảnh chụp màn hình

Các ảnh được dựng từ chính mã giao diện của ứng dụng với dữ liệu hư cấu.

### Điện thoại

| Kho mật khẩu | Mục | Sửa | Trình tạo | Báo cáo tình trạng |
|:---:|:---:|:---:|:---:|:---:|
| <img src="../../docs/screenshots/vi/phone-vault.webp" width="180" alt="Kho mật khẩu"> | <img src="../../docs/screenshots/vi/phone-detail.webp" width="180" alt="Mục"> | <img src="../../docs/screenshots/vi/phone-edit.webp" width="180" alt="Sửa"> | <img src="../../docs/screenshots/vi/phone-generator.webp" width="180" alt="Trình tạo"> | <img src="../../docs/screenshots/vi/phone-health.webp" width="180" alt="Báo cáo tình trạng"> |
| **Cài đặt** | **Thiết bị & đồng bộ** | **Sao lưu** | **Màn hình khóa** | **Giao diện tối** |
| <img src="../../docs/screenshots/vi/phone-settings.webp" width="180" alt="Cài đặt"> | <img src="../../docs/screenshots/vi/phone-sync.webp" width="180" alt="Thiết bị & đồng bộ"> | <img src="../../docs/screenshots/vi/phone-backup.webp" width="180" alt="Sao lưu"> | <img src="../../docs/screenshots/vi/phone-lock.webp" width="180" alt="Màn hình khóa"> | <img src="../../docs/screenshots/vi/phone-dark.webp" width="180" alt="Giao diện tối"> |

### Máy tính

| | |
|:---:|:---:|
| <img src="../../docs/screenshots/vi/desktop-lock.webp" alt="Màn hình khóa"><br>Màn hình khóa | <img src="../../docs/screenshots/vi/desktop-edit.webp" alt="Sửa"><br>Sửa |
| <img src="../../docs/screenshots/vi/desktop-generator.webp" alt="Trình tạo"><br>Trình tạo | <img src="../../docs/screenshots/vi/desktop-health.webp" alt="Báo cáo tình trạng"><br>Báo cáo tình trạng |
| <img src="../../docs/screenshots/vi/desktop-sync.webp" alt="Thiết bị & đồng bộ"><br>Thiết bị & đồng bộ | <img src="../../docs/screenshots/vi/desktop-settings.webp" alt="Cài đặt"><br>Cài đặt |
| <img src="../../docs/screenshots/vi/desktop-backup.webp" alt="Sao lưu"><br>Sao lưu | <img src="../../docs/screenshots/vi/desktop-restore.webp" alt="Khôi phục từ bản sao lưu"><br>Khôi phục từ bản sao lưu |
| <img src="../../docs/screenshots/vi/desktop-dark.webp" alt="Giao diện tối"><br>Giao diện tối | |

## Thiết kế bảo mật

Keystow chưa được bên thứ ba kiểm toán. Phần này mô tả những gì mã nguồn đang làm hiện nay; mọi đánh giá đều được hoan nghênh.

### Mật khẩu chính và khóa

- Mật khẩu chính không bao giờ được lưu và không bao giờ được gửi đi đâu. Nếu bạn quên, không ai có thể khôi phục kho mật khẩu.
- PBKDF2-HMAC-SHA256 với 600.000 vòng lặp và salt ngẫu nhiên 16 byte biến mật khẩu chính thành khóa chủ. Sau đó HKDF-SHA256 dẫn xuất hai khóa 256 bit riêng biệt: một cho cơ sở dữ liệu và một cho nội dung của các mục. Xem [`key_derivation.dart`](../../lib/core/crypto/key_derivation.dart).
- Sau 5 lần nhập sai liên tiếp, ứng dụng bắt bạn đợi trước mỗi lần thử mới: 30 giây, rồi 1, 5 và 15 phút. Tiện ích tự động điền trên iOS dùng chung bộ đếm này.

### Dữ liệu được lưu

- Toàn bộ cơ sở dữ liệu được mã hóa bằng [SQLCipher](https://www.zetetic.net/sqlcipher/). Ứng dụng từ chối tạo kho mật khẩu nếu thư viện SQLite đã nạp không phải là SQLCipher, và không thể mở kho mật khẩu đã mã hóa nếu thiếu nó.
- Nội dung của các mục (mật khẩu, khóa của mã xác minh, số thẻ, ghi chú, v.v.) được mã hóa thêm lần thứ hai bằng AES-256-GCM với nonce ngẫu nhiên cho mỗi lần ghi. Tiêu đề, dòng phụ hiển thị trong danh sách (chẳng hạn tên người dùng) và tên danh mục chỉ có lớp SQLCipher. Xem [`field_encryptor.dart`](../../lib/core/crypto/field_encryptor.dart).
- Có hai thứ được lưu bên ngoài cơ sở dữ liệu mã hóa: ảnh của biểu tượng tùy chỉnh, là các tệp thông thường trong thư mục riêng của ứng dụng; và nếu bạn bật tự động điền trên iOS, trang web cùng tên người dùng của từng mục đăng nhập, do iOS giữ để hiển thị gợi ý phía trên bàn phím. Cả hai đều không chứa mật khẩu.
- Khi bật mở khóa bằng sinh trắc học, các khóa dùng để mở khóa được giữ trong vùng lưu trữ an toàn của hệ thống (Keychain hoặc Keystore). Tính năng này tắt cho đến khi bạn bật.

### Khi ứng dụng đang mở

- Kho mật khẩu sẽ khóa khi bạn rời ứng dụng hoặc ngừng sử dụng, mặc định sau 30 giây. Bạn có thể đổi thời gian hoặc tắt đi. Khi khóa, các khóa mã hóa được xóa khỏi bộ nhớ trong phạm vi Dart cho phép.
- Mật khẩu đã sao chép được xóa khỏi bảng nhớ tạm sau 30 giây và được đánh dấu là nhạy cảm, để lịch sử bảng nhớ tạm và bảng nhớ tạm trên đám mây bỏ qua nếu hệ thống có hỗ trợ.
- Android chặn chụp màn hình theo mặc định. iOS ẩn nội dung trong trình chuyển đổi ứng dụng.

### Đồng bộ qua mạng cục bộ

- Mọi kết nối đều dùng [giao thức Noise](https://noiseprotocol.org/) với Curve25519, ChaCha20-Poly1305 và SHA-256. Phần triển khai nằm trong [`noise.dart`](../../lib/features/sync/transport/noise.dart) và được kiểm thử bằng các vector thử đã công bố.
- Ghép đôi bằng mã QR dùng quá trình bắt tay `XKpsk3`; mã chứa khóa công khai của thiết bị kia và một bí mật dùng một lần. Hai máy tính dùng `XX`, và bạn so sánh một số có 6 chữ số trên cả hai màn hình.
- Các kết nối sau đó dùng `IK`: mỗi bên đã biết khóa công khai của bên kia, và thiết bị chưa ghép đôi sẽ bị từ chối.
- Các thiết bị chỉ đồng bộ khi cả hai kho mật khẩu đều đang mở khóa. Trên máy tính, đồng bộ bảng nhớ tạm vẫn tiếp tục khi chỉ kho mật khẩu bị khóa và dừng lại khi màn hình khóa của hệ thống đang bật.

### Bản sao lưu

- Tệp `.pvbak` là một tệp ZIP chứa salt dùng để dẫn xuất khóa và một khối dữ liệu AES-256-GCM gồm các mục, danh mục và biểu tượng tùy chỉnh của bạn. Tệp được mã hóa trước khi rời ứng dụng và mở được bằng mật khẩu chính của bạn tại thời điểm tạo.
- Sao lưu tự động giữ 3 tệp mới nhất, cộng thêm một tệp cho mỗi ngày trong 7 ngày gần nhất có bản sao lưu.
- Đăng nhập Google chỉ được dùng khi sao lưu lên Google Drive hoặc khôi phục từ đó.

Để báo cáo lỗ hổng bảo mật, vui lòng làm theo [SECURITY.md](../../SECURITY.md) và không tạo issue công khai.

## Biên dịch từ mã nguồn

Bạn cần [Flutter](https://docs.flutter.dev/get-started/install) 3.44.9, phiên bản duy nhất mà dự án này được kiểm thử. Nếu dùng [fvm](https://fvm.app/), hãy chạy `fvm use 3.44.9` và thêm `fvm` vào trước các lệnh bên dưới.

```bash
flutter pub get
```

### iOS và macOS

Bạn cần Xcode và CocoaPods. Các plugin được liên kết qua CocoaPods, vì vậy hãy tắt Swift Package Manager cho các bản dựng này:

```bash
export FLUTTER_SWIFT_PACKAGE_MANAGER=false
flutter build ios --simulator --debug
```

Bản dựng cho trình giả lập không cần ký. Với macOS và iPhone thật, bạn cần có nhóm Apple Developer của riêng mình:

1. Sao chép `Signing.example.xcconfig` thành `Signing.local.xcconfig` và điền Team ID của bạn. Git bỏ qua tệp này.
2. Thay bundle ID bằng ID của bạn: `com.asen.password` trên iOS và Android, còn trên macOS là giá trị trong `macos/Runner/Configs/AppInfo.xcconfig`. Trên iOS, hãy thay cả App Group và vùng chứa iCloud. Nhờ App Group mà tiện ích tự động điền đọc được kho mật khẩu.
3. Để sao lưu lên Google Drive, hãy tạo OAuth client của riêng bạn rồi thay `GIDClientID` và URL scheme tương ứng trong `ios/Runner/Info.plist`.

Sau đó dựng bản macOS:

```bash
flutter build macos --debug
```

Bản gỡ lỗi có tên “Keystow Dev” và lưu dữ liệu tách biệt với ứng dụng đã phát hành.

### Android

```bash
flutter build apk --release
```

Nếu không có `android/key.properties`, bản phát hành sẽ được ký bằng khóa gỡ lỗi. Sao lưu Google Drive cần một OAuth client đã đăng ký cho tên gói và chứng chỉ ký của bạn. Đặt `KEYSTOW_DEV=1` để dựng một bản có ID `com.asen.password.dev`, có thể cài song song với bản thường.

### Windows

Bạn cần Visual Studio với workload “Desktop development with C++”.

```bash
flutter build windows --release
```

### Linux

```bash
sudo apt-get install clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev libsecret-1-dev libssl-dev libstdc++-12-dev
flutter build linux --release
```

Bản dựng chỉ chạy trên hệ thống có glibc cùng phiên bản hoặc mới hơn. Vì vậy CI dựng trên Ubuntu 22.04.

## Chạy kiểm thử

```bash
flutter analyze lib test integration_test tool/ui_test
flutter test
```

Toàn bộ có hơn 2.000 bài kiểm thử và mất vài phút. Trên Linux, hãy cài `libsqlite3-dev` trước.

`integration_test/` chạy trên thiết bị hoặc trình giả lập và kiểm tra nhiều thứ, trong đó có việc cơ sở dữ liệu có thật sự được mã hóa hay không. **Nó xóa kho mật khẩu của ứng dụng mà nó chạy trong đó**, vì vậy chỉ dùng với bản cài để thử. `tool/ui_test/` điều khiển ứng dụng máy tính bằng thao tác chuột và bàn phím thật; các workflow trong `.github/workflows/` cho biết cách khởi chạy.

## Cấu trúc dự án

```text
lib/
  core/        mã hóa, cơ sở dữ liệu, khóa, giao diện, điều hướng, khung máy tính
  features/
    auth/        thiết lập lần đầu, mở khóa
    vault/       mục, thùng rác, báo cáo tình trạng, tìm kiếm
    categories/  danh mục
    generator/   mật khẩu, cụm mật khẩu, PIN
    sync/        ghép đôi, kênh mã hóa, gộp, bảng nhớ tạm
    settings/    cài đặt, sao lưu, nhập và xuất
  l10n/        văn bản của 14 ngôn ngữ
packages/
  lan_discovery/  tìm thiết bị trong mạng cục bộ
ios/AutofillExtension/  tiện ích tự động điền cho iOS (Swift)
android/app/src/main/kotlin/…/autofill/  dịch vụ tự động điền cho Android (Kotlin)
macos/Runner/  thanh menu, cửa sổ nhanh, phím tắt toàn cục (Swift)
test/          kiểm thử đơn vị và widget; khóa và mật khẩu trong test/fixtures là dữ liệu thử công khai
integration_test/  kiểm thử chạy trên thiết bị
tool/          script cho biểu tượng, phông chữ, bản dịch và kiểm thử giao diện máy tính
```

Chú thích trong mã nguồn được viết bằng tiếng Trung.

## Quyền riêng tư và phản hồi

- [Chính sách quyền riêng tư](https://senjanson.github.io/keystow-support/privacy.html)
- Câu hỏi, lỗi và ý tưởng: [issue của keystow-support](https://github.com/senjanson/keystow-support/issues). Vui lòng không đưa vào mật khẩu thật, tệp sao lưu và dữ liệu cá nhân.
- Vấn đề bảo mật: [SECURITY.md](../../SECURITY.md)

## Giấy phép

Keystow được phát hành theo [Giấy phép Công cộng GNU v3.0](../../LICENSE). Bạn có thể sử dụng, nghiên cứu, sửa đổi và chia sẻ; nếu phân phối phiên bản đã sửa đổi, bạn phải công bố mã nguồn của nó theo cùng giấy phép. Các tài liệu liệt kê dưới đây có điều khoản riêng và không thuộc phạm vi của giấy phép này.

## Tài liệu của bên thứ ba và nhãn hiệu

**Biểu tượng thương hiệu.** `assets/icons/brands/` chứa logo của các trang web và ứng dụng, chỉ dùng để bạn nhận ra các mục của mình. Những tên và logo này là nhãn hiệu của chủ sở hữu tương ứng. Chúng không thuộc phạm vi của GPL, và Keystow không liên kết với, không được xác nhận hay tài trợ bởi bất kỳ công ty nào trong số đó. Nếu bạn sở hữu một nhãn hiệu và muốn gỡ hoặc thay đổi, vui lòng [tạo issue](https://github.com/senjanson/keystow-support/issues), yêu cầu sẽ được xử lý.

**Phông chữ.** Figtree, Geologica, JetBrains Mono, Rubik và Noto Sans SC, TC, JP và KR, theo SIL Open Font License 1.1. Một số tệp là tập con và đã được đổi tên. Toàn văn giấy phép nằm trong [`assets/fonts/licenses/`](../../assets/fonts/licenses/).

**Danh sách từ.** Trình tạo cụm mật khẩu dùng [EFF Large Wordlist](https://www.eff.org/dice), © Electronic Frontier Foundation, theo [CC BY 3.0 US](https://creativecommons.org/licenses/by/3.0/us/). Bốn từ có dấu gạch nối đã được bỏ.

**SQLCipher.** © Zetetic LLC, theo giấy phép kiểu BSD.

**Dữ liệu thử.** Các mẫu KeePass trong `test/fixtures/kdbx/` lấy từ kdbxweb, theo [giấy phép MIT](../../test/fixtures/kdbx/LICENSE).

Các gói Dart và Flutter giữ giấy phép riêng của chúng. Ứng dụng liệt kê tất cả trong Cài đặt → Giới thiệu → Giấy phép nguồn mở.
