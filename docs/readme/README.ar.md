<div align="center" dir="rtl">

<img src="../../assets/icon/app_icon.png" width="112" alt="Keystow">

# Keystow

**مدير كلمات مرور يعمل دون اتصال. تبقى خزنتك مشفّرة على أجهزتك أنت.**

[English](../../README.md) · [简体中文](../../README.zh-CN.md) · [繁體中文](README.zh-Hant.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Italiano](README.it.md) · [Português (Brasil)](README.pt-BR.md) · [Türkçe](README.tr.md) · [Русский](README.ru.md) · [Tiếng Việt](README.vi.md) · العربية

*هذا المستند مترجم. عند وجود اختلاف، تُعتمد [النسخة الإنجليزية](../../README.md).*

[App Store (iPhone)](https://apps.apple.com/app/id6848472509) ·
[سياسة الخصوصية](https://senjanson.github.io/keystow-support/privacy.html) ·
[الملاحظات](https://github.com/senjanson/keystow-support/issues) ·
[الأمان](../../SECURITY.md)

</div>

<div dir="rtl">

<img src="../../docs/screenshots/ar/desktop-vault.webp" alt="Keystow على الكمبيوتر: قائمة العناصر في اليمين، وتسجيل دخول مع رمز التحقق في اليسار">

## نبذة

يحفظ Keystow بيانات تسجيل الدخول والبطاقات والهويات والملاحظات الآمنة في قاعدة بيانات مشفّرة على جهازك. لا حاجة إلى إنشاء حساب، ولا يوجد خادم لـ Keystow. إذا كنت تستخدم عدة أجهزة، فإنها تتزامن مباشرة فيما بينها عبر شبكتك المحلية. وإذا أردت نسخة في مكان آخر، يستطيع Keystow حفظ نسخ احتياطية مشفّرة في iCloud Drive أو Google Drive الخاص بك.

التطبيق مكتوب بـ Flutter، مع شيفرة أصلية (native) للملء التلقائي واللوحة السريعة في macOS والعثور على الأجهزة في الشبكة المحلية.

## المحتويات

- [نبذة](#نبذة)
- [الميزات](#الميزات)
- [المنصات](#المنصات)
- [لقطات الشاشة](#لقطات-الشاشة)
- [تصميم الأمان](#تصميم-الأمان)
- [البناء من المصدر](#البناء-من-المصدر)
- [تشغيل الاختبارات](#تشغيل-الاختبارات)
- [بنية المشروع](#بنية-المشروع)
- [الخصوصية والملاحظات](#الخصوصية-والملاحظات)
- [الترخيص](#الترخيص)
- [مواد الجهات الخارجية والعلامات التجارية](#مواد-الجهات-الخارجية-والعلامات-التجارية)

## الميزات

**الخزنة**

- بيانات تسجيل الدخول والبطاقات والهويات والملاحظات الآمنة، مع الفئات والمفضلة والملاحظات والحقول المخصصة
- رموز المصادقة الثنائية (TOTP) بجانب بيانات تسجيل الدخول؛ أضفها بمسح رمز QR أو باختيار صورة أو بكتابة المفتاح
- سجل كلمات المرور لكل تسجيل دخول، وسلة مهملات تُفرغ نفسها بعد 30 يومًا
- تقرير سلامة يكشف كلمات المرور الضعيفة والمُعاد استخدامها، ويُحسب على الجهاز نفسه
- لكل عنصر مفتاح خاص به، بشكل ولون مميزين، فيسهل التعرف عليه في القائمة

**المولّد**

- كلمات مرور عشوائية (4–64 حرفًا)، وعبارات مرور (3–8 كلمات)، ورموز PIN (4–12 رقمًا)

**الملء التلقائي**

- ملحق موفّر بيانات الاعتماد على iOS وخدمة الملء التلقائي على Android، ولكل منهما شاشة خاصة لفتح القفل
- يمكن ملء رموز التحقق على iOS 18 والأحدث، أو نسخها عند ملء كلمة المرور

**المزامنة بين أجهزتك**

- مزامنة الخزنة عبر الشبكة المحلية، دون أي خادم وسيط
- الإقران بمسح رمز QR، أو بمقارنة رقم من 6 خانات بين جهازي كمبيوتر
- إذا تغيّر العنصر نفسه على جهازين، يُحتفظ بالنسختين وتختار أنت
- يمكن التراجع عن الدمج الأول خلال 7 أيام
- مزامنة اختيارية للحافظة، تُضبط لكل جهاز على حدة

**النسخ الاحتياطي والاستيراد والتصدير**

- نسخ احتياطية مشفّرة تلقائية في مجلد تختاره، وكذلك على iCloud Drive أو Google Drive من الهاتف
- الاستيراد من Bitwarden (CSV وJSON وJSON المحمي بكلمة مرور)، و1Password (CSV و1PUX)، وKeePass وKeePassXC (KDBX وXML وCSV)، وLastPass وDashlane وEnpass وChrome وEdge وFirefox وSafari
- التصدير إلى نسخة احتياطية مشفّرة، أو إلى CSV أو JSON كنص عادي بعد تحذير

**على كل المنصات**

- 14 لغة: الإسبانية والألمانية والإنجليزية والإيطالية والبرتغالية والتركية والروسية والصينية (المبسّطة والتقليدية) والعربية والفرنسية والفيتنامية والكورية واليابانية
- مظهر فاتح ومظهر داكن، وتخطيط من صفحتين لجهاز iPhone Duo ونوافذ الكمبيوتر

## المنصات

| المنصة | الحالة | الملء التلقائي | فتح القفل بالقياسات الحيوية | النسخ الاحتياطي السحابي | المزامنة عبر الشبكة المحلية |
|---|---|---|---|---|---|
| <span dir="ltr">iPhone (iOS 15.5+)</span> | متاح على [App Store](https://apps.apple.com/app/id6848472509) | نعم | Face ID, Touch ID | iCloud Drive, Google Drive | نعم |
| <span dir="ltr">Android 10+</span> | يعمل، ولم يُنشر في أي متجر بعد | نعم | نعم | Google Drive | نعم |
| <span dir="ltr">macOS 12+</span> | يعمل، ولم يُصدر بعد | لا | Touch ID | لا | نعم |
| Windows | قيد التطوير | لا | لم يُتحقق منه | لا | نعم |
| Linux | قيد التطوير | لا | لا | لا | نعم |

- يتضمن macOS أيضًا لوحة سريعة في شريط القوائم مع اختصار عام، وتُقفل الخزنة عند دخول Mac في وضع السكون.
- تُفحص نسختا Windows وLinux باختبارات واجهة آلية على GitHub Actions. لا تتوفر فيهما بعد أيقونة في شريط النظام ولا اختصار عام ولا برنامج تثبيت. اختُبر هناك الإقران بين تطبيقين على النظام نفسه، أما المزامنة مع هاتف أو جهاز Mac حقيقي فلم تُختبر بعد.
- على Linux، لا يعمل التطبيق من دون libsecret. ثبّته أولًا: <code dir="ltr">sudo apt install libsecret-1-0</code> على Debian وUbuntu، و<code dir="ltr">sudo dnf install libsecret</code> على Fedora، و<code dir="ltr">sudo pacman -S libsecret</code> على Arch.
- على Linux، تحتاج المزامنة إلى سلسلة مفاتيح للنظام (GNOME Keyring أو KWallet) وإلى Avahi للعثور على الأجهزة.

## لقطات الشاشة

اللقطات مُولّدة من شيفرة واجهة التطبيق نفسها، ببيانات وهمية.

### الهاتف

| الخزنة | العنصر | تعديل | المولّد | تقرير السلامة |
|:---:|:---:|:---:|:---:|:---:|
| <img src="../../docs/screenshots/ar/phone-vault.webp" width="180" alt="الخزنة"> | <img src="../../docs/screenshots/ar/phone-detail.webp" width="180" alt="العنصر"> | <img src="../../docs/screenshots/ar/phone-edit.webp" width="180" alt="تعديل"> | <img src="../../docs/screenshots/ar/phone-generator.webp" width="180" alt="المولّد"> | <img src="../../docs/screenshots/ar/phone-health.webp" width="180" alt="تقرير السلامة"> |
| **الإعدادات** | **الأجهزة والمزامنة** | **النسخ الاحتياطي** | **شاشة القفل** | **المظهر الداكن** |
| <img src="../../docs/screenshots/ar/phone-settings.webp" width="180" alt="الإعدادات"> | <img src="../../docs/screenshots/ar/phone-sync.webp" width="180" alt="الأجهزة والمزامنة"> | <img src="../../docs/screenshots/ar/phone-backup.webp" width="180" alt="النسخ الاحتياطي"> | <img src="../../docs/screenshots/ar/phone-lock.webp" width="180" alt="شاشة القفل"> | <img src="../../docs/screenshots/ar/phone-dark.webp" width="180" alt="المظهر الداكن"> |

### الكمبيوتر

| | |
|:---:|:---:|
| <img src="../../docs/screenshots/ar/desktop-lock.webp" alt="شاشة القفل"><br>شاشة القفل | <img src="../../docs/screenshots/ar/desktop-edit.webp" alt="تعديل"><br>تعديل |
| <img src="../../docs/screenshots/ar/desktop-generator.webp" alt="المولّد"><br>المولّد | <img src="../../docs/screenshots/ar/desktop-health.webp" alt="تقرير السلامة"><br>تقرير السلامة |
| <img src="../../docs/screenshots/ar/desktop-sync.webp" alt="الأجهزة والمزامنة"><br>الأجهزة والمزامنة | <img src="../../docs/screenshots/ar/desktop-settings.webp" alt="الإعدادات"><br>الإعدادات |
| <img src="../../docs/screenshots/ar/desktop-backup.webp" alt="النسخ الاحتياطي"><br>النسخ الاحتياطي | <img src="../../docs/screenshots/ar/desktop-restore.webp" alt="الاستعادة من نسخة احتياطية"><br>الاستعادة من نسخة احتياطية |
| <img src="../../docs/screenshots/ar/desktop-dark.webp" alt="المظهر الداكن"><br>المظهر الداكن | |

## تصميم الأمان

لم يخضع Keystow لتدقيق من جهة خارجية. يصف هذا القسم ما تفعله الشيفرة اليوم، والمراجعات موضع ترحيب.

### كلمة المرور الرئيسية والمفاتيح

- لا تُحفظ كلمة المرور الرئيسية أبدًا ولا تُرسل إلى أي مكان. إذا نسيتها، فلن يتمكن أحد من استعادة الخزنة.
- يحوّل PBKDF2-HMAC-SHA256، مع 600,000 تكرار وقيمة ملح (salt) عشوائية من 16 بايت، كلمة المرور الرئيسية إلى مفتاح رئيسي. ثم يشتق HKDF-SHA256 مفتاحين منفصلين من 256 بت: واحد لقاعدة البيانات وواحد لمحتوى العناصر. راجع [<code dir="ltr">key_derivation.dart</code>](../../lib/core/crypto/key_derivation.dart).
- بعد 5 محاولات خاطئة متتالية، يُلزمك التطبيق بالانتظار قبل كل محاولة جديدة: 30 ثانية، ثم 1 و5 و15 دقيقة. ويستخدم ملحق الملء التلقائي على iOS العدّاد نفسه.

### البيانات المحفوظة

- قاعدة البيانات كلها مشفّرة بواسطة [SQLCipher](https://www.zetetic.net/sqlcipher/). يرفض التطبيق إنشاء خزنة إذا لم تكن مكتبة SQLite المحمّلة هي SQLCipher، ولا يمكن فتح خزنة مشفّرة من دونها.
- يُشفَّر محتوى العناصر (كلمات المرور ومفاتيح رموز التحقق وأرقام البطاقات والملاحظات وغيرها) مرة ثانية باستخدام AES-256-GCM مع قيمة nonce عشوائية عند كل كتابة. أما العناوين والعنوان الفرعي الظاهر في القائمة (مثل اسم المستخدم) وأسماء الفئات فتحميها طبقة SQLCipher فقط. راجع [<code dir="ltr">field_encryptor.dart</code>](../../lib/core/crypto/field_encryptor.dart).
- يُحفظ شيئان خارج قاعدة البيانات المشفّرة: صور الأيقونات المخصصة، كملفات عادية في مجلد التطبيق الخاص؛ وإذا فعّلت الملء التلقائي على iOS، موقع الويب واسم المستخدم لكل تسجيل دخول، ويحتفظ بهما iOS لعرض الاقتراحات فوق لوحة المفاتيح. ولا يحتوي أي منهما على كلمات مرور.
- عند تفعيل فتح القفل بالقياسات الحيوية، تُحفظ مفاتيح فتح القفل في مخزن النظام الآمن (Keychain أو Keystore). وتبقى الميزة متوقفة حتى تفعّلها أنت.

### أثناء فتح التطبيق

- تُقفل الخزنة عندما تغادر التطبيق أو تتوقف عن استخدامه، بعد 30 ثانية افتراضيًا. يمكن تغيير المدة أو إيقافها. وعند القفل تُمحى المفاتيح من الذاكرة بقدر ما يسمح به Dart.
- تُمسح كلمة المرور المنسوخة من الحافظة بعد 30 ثانية، وتوضع عليها علامة «حساسة» حتى يتجاهلها سجل الحافظة والحافظات السحابية حيث يدعم النظام ذلك.
- يمنع Android لقطات الشاشة افتراضيًا. ويُخفي iOS المحتوى في مبدّل التطبيقات.

### المزامنة عبر الشبكة المحلية

- يستخدم كل اتصال [بروتوكول Noise](https://noiseprotocol.org/) مع Curve25519 وChaCha20-Poly1305 وSHA-256. الشيفرة موجودة في [<code dir="ltr">noise.dart</code>](../../lib/features/sync/transport/noise.dart) وتُختبر بمتجهات اختبار منشورة.
- يستخدم الإقران برمز QR مصافحة <code dir="ltr">XKpsk3</code>؛ ويحتوي الرمز على المفتاح العام للجهاز الآخر وعلى سر يُستخدم مرة واحدة. ويستخدم جهازا الكمبيوتر <code dir="ltr">XX</code>، وتقارن أنت رقمًا من 6 خانات على الشاشتين.
- تستخدم الاتصالات اللاحقة <code dir="ltr">IK</code>: يعرف كل طرف المفتاح العام للآخر مسبقًا، وتُرفض الأجهزة غير المقترنة.
- لا تتزامن الأجهزة إلا عندما تكون الخزنتان مفتوحتي القفل. وعلى الكمبيوتر، تستمر مزامنة الحافظة عندما تكون الخزنة وحدها مقفلة، وتتوقف أثناء ظهور شاشة قفل النظام.

### النسخ الاحتياطية

- ملف <code dir="ltr">.pvbak</code> هو ملف ZIP يضم قيمة الملح المستخدمة في اشتقاق المفتاح وكتلة بيانات واحدة مشفّرة بـ AES-256-GCM فيها عناصرك وفئاتك وأيقوناتك المخصصة. يُشفَّر قبل خروجه من التطبيق، ويُفتح بكلمة المرور الرئيسية التي كانت لديك وقت إنشائه.
- يحتفظ النسخ الاحتياطي التلقائي بأحدث 3 ملفات، إضافة إلى ملف واحد لكل يوم من آخر 7 أيام فيها نسخة احتياطية.
- لا يُستخدم تسجيل الدخول إلى Google إلا عند النسخ الاحتياطي إلى Google Drive أو الاستعادة منه.

للإبلاغ عن ثغرة أمنية، اتبع [SECURITY.md](../../SECURITY.md) ولا تفتح issue عامة.

## البناء من المصدر

تحتاج إلى [Flutter](https://docs.flutter.dev/get-started/install) 3.44.9، وهو الإصدار الوحيد الذي يُختبر به هذا المشروع. مع [fvm](https://fvm.app/)، نفّذ <code dir="ltr">fvm use 3.44.9</code> وضع <code dir="ltr">fvm</code> قبل الأوامر أدناه.

</div>

```bash
flutter pub get
```

<div dir="rtl">

### iOS وmacOS

تحتاج إلى Xcode وCocoaPods. تُربط الإضافات عبر CocoaPods، لذا أوقف Swift Package Manager عند البناء:

</div>

```bash
export FLUTTER_SWIFT_PACKAGE_MANAGER=false
flutter build ios --simulator --debug
```

<div dir="rtl">

لا يحتاج إصدار المحاكي إلى توقيع. أما macOS وجهاز iPhone حقيقي فيحتاجان إلى فريق Apple Developer خاص بك:

1. انسخ <code dir="ltr">Signing.example.xcconfig</code> إلى <code dir="ltr">Signing.local.xcconfig</code> واكتب Team ID الخاص بك. يتجاهل Git هذا الملف.
2. استبدل Bundle ID بالخاص بك: <code dir="ltr">com.asen.password</code> على iOS وAndroid، والمعرّف الموجود في <code dir="ltr">macos/Runner/Configs/AppInfo.xcconfig</code> على macOS. وعلى iOS استبدل أيضًا App Group وحاوية iCloud. فـ App Group هو ما يتيح لملحق الملء التلقائي قراءة الخزنة.
3. للنسخ الاحتياطي على Google Drive، أنشئ عميل OAuth خاصًا بك واستبدل <code dir="ltr">GIDClientID</code> ومخطط URL المقابل في <code dir="ltr">ios/Runner/Info.plist</code>.

ثم ابنِ إصدار macOS:

</div>

```bash
flutter build macos --debug
```

<div dir="rtl">

اسم إصدار التصحيح «Keystow Dev»، ويحفظ بياناته منفصلة عن التطبيق المنشور.

### Android

</div>

```bash
flutter build apk --release
```

<div dir="rtl">

من دون <code dir="ltr">android/key.properties</code>، تُوقَّع إصدارات النشر بمفتاح التصحيح. ويحتاج النسخ الاحتياطي على Google Drive إلى عميل OAuth مسجّل باسم الحزمة وشهادة التوقيع الخاصين بك. اضبط <code dir="ltr">KEYSTOW_DEV=1</code> لبناء نسخة بالمعرّف <code dir="ltr">com.asen.password.dev</code> يمكن تثبيتها بجانب النسخة العادية.

### Windows

تحتاج إلى Visual Studio مع حزمة العمل «<span dir="ltr">Desktop development with C++</span>».

</div>

```bash
flutter build windows --release
```

<div dir="rtl">

### Linux

</div>

```bash
sudo apt-get install clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev libsecret-1-dev libssl-dev libstdc++-12-dev
flutter build linux --release
```

<div dir="rtl">

لا يعمل الإصدار المبني إلا على أنظمة فيها glibc بالإصدار نفسه أو أحدث. لذلك يجري البناء في CI على Ubuntu 22.04.

## تشغيل الاختبارات

</div>

```bash
flutter analyze lib test integration_test tool/ui_test
flutter test
```

<div dir="rtl">

يضم التشغيل الكامل أكثر من 2,000 اختبار ويستغرق عدة دقائق. على Linux، ثبّت <code dir="ltr">libsqlite3-dev</code> أولًا.

يعمل <code dir="ltr">integration_test/</code> على جهاز أو محاكٍ، ويتحقق من أمور منها أن قاعدة البيانات مشفّرة فعلًا. **وهو يمسح خزنة التطبيق الذي يعمل فيه**، لذا لا تستخدمه إلا مع تثبيت مخصص للاختبار. ويتحكم <code dir="ltr">tool/ui_test/</code> في تطبيق الكمبيوتر بإدخال حقيقي من الماوس ولوحة المفاتيح؛ وتوضح ملفات <code dir="ltr">.github/workflows/</code> طريقة تشغيله.

## بنية المشروع

</div>

```text
lib/
  core/        التشفير وقاعدة البيانات والقفل والسمة والتنقل وإطار الكمبيوتر
  features/
    auth/        الإعداد الأول وفتح القفل
    vault/       العناصر وسلة المهملات وتقرير السلامة والبحث
    categories/  الفئات
    generator/   كلمات المرور وعبارات المرور والرموز الرقمية
    sync/        الإقران والقناة المشفّرة والدمج والحافظة
    settings/    الإعدادات والنسخ الاحتياطي والاستيراد والتصدير
  l10n/        النصوص بـ 14 لغة
packages/
  lan_discovery/  العثور على الأجهزة في الشبكة المحلية
ios/AutofillExtension/  ملحق الملء التلقائي
android/app/src/main/kotlin/…/autofill/  خدمة الملء التلقائي
macos/Runner/  شريط القوائم واللوحة السريعة والاختصار العام
test/          اختبارات الوحدات والواجهة، وما فيها من مفاتيح وكلمات مرور بيانات اختبار علنية
integration_test/  اختبارات تعمل على جهاز
tool/          نصوص برمجية للأيقونات والخطوط والترجمات واختبارات واجهة الكمبيوتر
```

<div dir="rtl">

تعليقات الشيفرة مكتوبة بالصينية.

## الخصوصية والملاحظات

- [سياسة الخصوصية](https://senjanson.github.io/keystow-support/privacy.html)
- الأسئلة والأخطاء والأفكار: [صفحة keystow-support](https://github.com/senjanson/keystow-support/issues). يُرجى عدم إدراج كلمات مرور حقيقية أو ملفات نسخ احتياطية أو بيانات شخصية.
- المشكلات الأمنية: [SECURITY.md](../../SECURITY.md)

## الترخيص

يُنشر Keystow بموجب [رخصة جنو العمومية العامة v3.0](../../LICENSE). يمكنك استخدامه ودراسته وتعديله ومشاركته؛ وإذا وزّعت نسخة معدّلة، فعليك نشر شيفرتها المصدرية بالرخصة نفسها. للمواد المذكورة أدناه شروطها الخاصة ولا تشملها هذه الرخصة.

## مواد الجهات الخارجية والعلامات التجارية

**أيقونات العلامات التجارية.** يضم <code dir="ltr">assets/icons/brands/</code> شعارات مواقع وتطبيقات، ولا تُستخدم إلا لمساعدتك على التعرف على عناصرك. هذه الأسماء والشعارات علامات تجارية لأصحابها، ولا تشملها رخصة GPL، وليس لـ Keystow أي ارتباط بهذه الشركات ولا يحظى بتأييدها أو رعايتها. إذا كنت تملك إحدى هذه العلامات وتريد إزالتها أو تغييرها، فيُرجى [فتح issue](https://github.com/senjanson/keystow-support/issues) وسيُعالج الطلب.

**الخطوط.** Figtree وGeologica وJetBrains Mono وRubik وNoto Sans SC وTC وJP وKR، بموجب SIL Open Font License 1.1. بعض الملفات مجموعات جزئية وأُعيدت تسميتها. نصوص التراخيص في [<code dir="ltr">assets/fonts/licenses/</code>](../../assets/fonts/licenses/).

**قائمة الكلمات.** يستخدم مولّد عبارات المرور [EFF Large Wordlist](https://www.eff.org/dice)، © Electronic Frontier Foundation، بموجب [CC BY 3.0 US](https://creativecommons.org/licenses/by/3.0/us/). أُزيلت أربع كلمات تحتوي على شرطة.

**SQLCipher.** © Zetetic LLC، بموجب رخصة على نمط BSD.

**بيانات الاختبار.** عينات KeePass في <code dir="ltr">test/fixtures/kdbx/</code> مأخوذة من kdbxweb، بموجب [رخصة MIT](../../test/fixtures/kdbx/LICENSE).

تحتفظ حزم Dart وFlutter بتراخيصها الخاصة. ويعرضها التطبيق كلها في الإعدادات ← حول ← تراخيص المصادر المفتوحة.

</div>
