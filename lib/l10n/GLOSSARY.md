# Keystow 术语表和翻译规则

加文案、改文案、翻译时都照这里做。同一个概念在一种语言里只用一种说法。系统功能和设置路径用苹果（iOS）在该语言里的官方叫法；只出现在安卓上的说明（例如 Chrome 的自动填充服务）用安卓的官方叫法。改动术语时同步改全部 ARB。

文件：模板 `app_en.arb`；简中 `app_zh.arb`；繁中 `app_zh_Hant.arb`（`@@locale` = `zh_Hant`）；巴西葡语 `app_pt.arb`（`@@locale` = `pt`，pt-PT 用户也用它）；其余为 `app_<语言>.arb`。改完运行 `python3 tool/check_l10n.py <语言>`。

## 通用规则

1. **意思以英文为准，简中作参考**。简中有时比英文说得更清楚，可以参考它的处理，但不要照搬中文的句式。
2. **安全和数据丢失的话一个字都不能弱化**：“无法找回”“永久删除”“会覆盖”“不会被包含”“明文”这类后果和否定必须完整保留，不能改成委婉或模糊的说法；确认按钮必须是动作本身（删除、清空、覆盖），不能译成“确定 / OK”。
3. **占位符原样保留**：`{title}`、`{count}` 等名字不能改、不能翻译，位置按目标语言语序放。复数用 ICU：`{count, plural, one{…} other{…}}`。
   - 俄语必须有 `one few many other`；阿拉伯语必须有 `zero(或 =0) one(或 =1) two(或 =2) few many other`；其他语言至少 `other`。
   - 法语、巴西葡语、俄语的 `one` 分支必须写出 `{count}`（它们的 one 不只对应 1）。英文 `=1{1 second}` 这种写死数字的写法只在 one 只对应 1 的语言里可以照抄。
   - 没有单复数的语言（日、韩、中、越，以及土耳其语名词跟在数字后不变复数）可以只写 `other{…}`，也可以保留英文的 `=0` / `=1` 分支。
   - 嵌套片段要一起看：`settingsImportSuccess` 后面会接 `settingsImportSuccessReplaced` 等以“, ”开头的片段，`settingsImportBitwardenSuccess` 的分支里嵌 `{skipped}{errors}`；译文要能拼成通顺的一句。
4. **不翻译**：Keystow、iCloud、Google、Google Drive、Bitwarden、1Password、KeePass、KeePassXC、LastPass、Enpass、Dashlane、Proton Pass、NordPass、RoboForm、Chrome、Edge、Firefox、Safari、Android、iOS、macOS、TOTP、URL、CSV、JSON、XML、CVV、PIN、Face ID / Touch ID（中文和繁中见下表）、文件扩展名（`.pvbak`、`.1pux`、`.kdbx`）、`androidapp://`、文件夹名 `PasswordVault Backups`、示例里的路径 `~/Documents`。
5. **系统界面名字**（设置路径、按钮名）照该语言 iOS 的原文写，路径分隔符统一用 ` › `。下表没列到的系统名，按苹果官方用词翻，并在汇报里列出来。
6. **长度**：底部导航三项（`navVault`、`navGenerator`、`navSettings`）要短，拉丁 / 西里尔字母不超过 12 个字符，中日韩不超过 4 个字；按钮尽量短；标题最多两行。不要为了省地方用不常见的缩写。
7. **大小写**：英文全大写的（`settingsAutoLockPickerTitle`、`vaultHealthScoreOf100`）在拉丁和西里尔字母语言里也可以全大写（土耳其语注意 i → İ），中日韩、阿拉伯语正常写。其余按该语言的句子大小写习惯，不要照搬英文的标题式大写（德语名词照常大写）。
8. **标点**：用该语言自己的标点和引号。
   - 引号：de „…“、fr « … »（引号内侧加不换行空格）、es / it / pt-BR “…”、ru «…»、tr / vi “…”、ja / zh-Hant 「…」、ko ‘…’ 或 “…”、ar «…» 或 ”…“。
   - 法语在 `: ; ! ?` 前加不换行空格（U+00A0）。
   - 阿拉伯语用 `،` `؛` `؟`，数字用西文数字 0–9。
   - 省略号统一用一个字符 `…`。
   - `settingsBackupTargetSeparator` 是把几个备份位置连起来的分隔符：中日用 `、`，阿拉伯语用 `، `，其他语言用 `, `。
9. **语气和称呼**（照苹果在该语言的系统用法）：
   | 语言 | 规则 |
   |---|---|
   | zh-Hant | 台湾用语（設定、檔案、資料、帳號、登入、網路、訊息、App）；不要直接繁简转换 |
   | ja | です・ます体；按钮和标题用名词或简短动词形（「保存」「削除」）；外来语按苹果写法（パスワード、バックアップ） |
   | ko | 해요체；按钮和标题用名词形（저장, 삭제） |
   | de | du（苹果德语系统用 du）；按钮用不定式（Speichern、Löschen） |
   | fr | vous；按钮用不定式（Enregistrer、Supprimer） |
   | es | tú；西班牙通用西语，避免地区俚语；按钮用不定式 |
   | it | tu；按钮用命令式（Salva、Elimina，和苹果意大利语一致） |
   | pt-BR | você；巴西用语（arquivo、tela、celular、senha） |
   | tr | siz（-iniz / -ınız）；按钮用动词原形（Kaydet、Sil） |
   | ru | вы（小写）；按钮用不定式（Сохранить、Удалить）；ё 照常写 |
   | vi | bạn；按钮简短（Lưu、Xóa） |
   | ar | 现代标准阿拉伯语；称呼用阳性单数（苹果惯例）；按钮用祈使或动名词，简短 |

## 术语

| 概念（en） | zh-Hans（现有） | zh-Hant | ja | ko | de | fr | es | it | pt-BR | tr | ru | vi | ar |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| master password | 主密码 | 主密碼 | マスターパスワード | 마스터 비밀번호 | Master-Passwort | mot de passe principal | contraseña maestra | password principale | senha mestra | ana parola | мастер-пароль | mật khẩu chính | كلمة المرور الرئيسية |
| password（App 里的） | 密码 | 密碼 | パスワード | 비밀번호 | Passwort | mot de passe | contraseña | password | senha | parola | пароль | mật khẩu | كلمة المرور |
| vault | 密码库 | 密碼庫 | 保管庫 | 보관함 | Tresor | coffre-fort | caja fuerte | cassaforte | cofre | kasa | хранилище | kho mật khẩu | الخزنة |
| item / entry | 条目 | 項目 | 項目 | 항목 | Eintrag | élément | elemento | elemento | item | öğe | запись | mục | عنصر |
| Login（条目类型，名词） | 登录 | 登入資料 | ログイン | 로그인 | Login | Identifiant | Inicio de sesión | Login | Login | Giriş | Логин | Đăng nhập | تسجيل دخول |
| Card（条目类型） | 银行卡 | 卡片 | カード | 카드 | Karte | Carte | Tarjeta | Carta | Cartão | Kart | Карта | Thẻ | بطاقة |
| Identity（条目类型） | 身份 | 身分 | 個人情報 | 신원 | Identität | Identité | Identidad | Identità | Identidade | Kimlik | Личные данные | Danh tính | الهوية |
| (Secure) note | 安全备注 / 备注 | 安全備註 / 備註 | セキュアメモ / メモ | 보안 메모 / 메모 | Sichere Notiz / Notiz | Note sécurisée / Note | Nota segura / Nota | Nota sicura / Nota | Nota segura / Nota | Güvenli not / Not | Защищённая заметка / Заметка | Ghi chú bảo mật / Ghi chú | ملاحظة آمنة / ملاحظة |
| category | 分类 | 分類 | カテゴリ | 카테고리 | Kategorie | catégorie | categoría | categoria | categoria | kategori | категория | danh mục | فئة |
| Favorites | 收藏 | 最愛 | お気に入り | 즐겨찾기 | Favoriten | Favoris | Favoritos | Preferiti | Favoritos | Favoriler | Избранное | Yêu thích | المفضلة |
| Trash | 废纸篓 | 垃圾桶 | ゴミ箱 | 휴지통 | Papierkorb | Corbeille | Papelera | Cestino | Lixeira | Çöp Kutusu | Корзина | Thùng rác | سلة المهملات |
| restore (from Trash) | 恢复 | 復原 | 戻す | 복구 | Wiederherstellen | Restaurer | Restaurar | Ripristina | Restaurar | Geri yükle | Восстановить | Khôi phục | استعادة |
| delete permanently | 永久删除 | 永久刪除 | 完全に削除 | 영구 삭제 | Endgültig löschen | Supprimer définitivement | Eliminar definitivamente | Elimina definitivamente | Apagar permanentemente | Kalıcı olarak sil | Удалить навсегда | Xóa vĩnh viễn | حذف نهائيًا |
| AutoFill（功能） | 自动填充 | 自動填寫 | 自動入力 | 자동 완성 | Automatisch ausfüllen | Remplissage automatique | Autorrelleno | Inserimento automatico | Preenchimento Automático | Otomatik Doldurma | Автозаполнение | Tự động điền | الملء التلقائي |
| AutoFill & Passwords（iOS 设置项） | 自动填充与密码 | 自動填寫與密碼 | 自動入力とパスワード | 자동 완성 및 암호 | Automatisch ausfüllen & Passwörter | Remplissage automatique et mots de passe | Autorrelleno y contraseñas | Inserimento automatico e password | Preenchimento Automático e Senhas | Otomatik Doldurma ve Parolalar | Автозаполнение и пароли | Tự động điền & mật khẩu | الملء التلقائي وكلمات السر |
| Passwords（苹果的“密码”App、键盘上的按钮） | 密码 | 密碼 | パスワード | 암호 | Passwörter | Mots de passe | Contraseñas | Password | Senhas | Parolalar | Пароли | Mật khẩu | كلمات السر |
| Settings › General（iOS 设置路径） | 设置 › 通用 | 設定 › 一般 | 設定 › 一般 | 설정 › 일반 | Einstellungen › Allgemein | Réglages › Général | Ajustes › General | Impostazioni › Generali | Ajustes › Geral | Ayarlar › Genel | Настройки › Основные | Cài đặt › Cài đặt chung | الإعدادات › عام |
| verification code（TOTP 当前码） | 验证码 | 驗證碼 | 確認コード | 인증 코드 | Bestätigungscode | code de validation | código de verificación | codice di verifica | código de verificação | doğrulama kodu | код проверки | mã xác minh | رمز التحقق |
| two-factor / two-step verification | 两步验证 | 雙重驗證 | 2ファクタ認証 | 이중 인증 | Zwei-Faktor-Authentifizierung | identification à deux facteurs | autenticación de dos factores | autenticazione a due fattori | autenticação de dois fatores | iki faktörlü kimlik doğrulama | двухфакторная аутентификация | xác thực hai yếu tố | المصادقة الثنائية |
| TOTP secret / key | TOTP 密钥 | TOTP 金鑰 | TOTP キー | TOTP 키 | TOTP-Schlüssel | clé TOTP | clave TOTP | chiave TOTP | chave TOTP | TOTP anahtarı | ключ TOTP | khóa TOTP | مفتاح TOTP |
| generator（功能 / 页面） | 生成器 | 產生器 | ジェネレータ（底部导航用短形「生成」） | 생성기 | Generator | Générateur | Generador | Generatore | Gerador | Oluşturucu | Генератор | Trình tạo | المولّد |
| passphrase | 助记词 | 密碼短語 | パスフレーズ | 암호 문구 | Passphrase | phrase secrète | frase de contraseña | passphrase | frase secreta | parola öbeği | парольная фраза | cụm mật khẩu | عبارة مرور |
| strength | 强度 | 強度 | 強度 | 강도 | Stärke | robustesse | seguridad | sicurezza | força | güç | надёжность | độ mạnh | القوة |
| weak / reused（密码） | 弱 / 重复使用 | 弱 / 重複使用 | 弱い / 使い回し | 약함 / 재사용 | schwach / mehrfach verwendet | faible / réutilisé | débil / reutilizada | debole / riutilizzata | fraca / reutilizada | zayıf / tekrar kullanılan | слабый / повторяющийся | yếu / dùng lại | ضعيفة / مُعاد استخدامها |
| Password Health / health report | 密码健康 / 健康报告 | 密碼健康 / 健康報告 | パスワードの安全性 / 安全性レポート | 비밀번호 상태 / 상태 보고서 | Passwortsicherheit / Sicherheitsbericht | Santé des mots de passe / Rapport de santé | Estado de las contraseñas / Informe de estado | Salute delle password / Rapporto sulla salute | Saúde das senhas / Relatório de saúde | Parola sağlığı / Sağlık raporu | Надёжность паролей / Отчёт о надёжности | Tình trạng mật khẩu / Báo cáo tình trạng | سلامة كلمات المرور / تقرير السلامة |
| lock / unlock | 锁定 / 解锁 | 鎖定 / 解鎖 | ロック / ロック解除 | 잠금 / 잠금 해제 | sperren / entsperren | verrouiller / déverrouiller | bloquear / desbloquear | bloccare / sbloccare | bloquear / desbloquear | kilitle / kilidi aç | заблокировать / разблокировать | khóa / mở khóa | قفل / فتح القفل |
| Auto-lock | 自动锁定 | 自動鎖定 | 自動ロック | 자동 잠금 | Automatische Sperre | Verrouillage automatique | Bloqueo automático | Blocco automatico | Bloqueio automático | Otomatik kilit | Автоблокировка | Tự động khóa | القفل التلقائي |
| biometric unlock | 生物识别解锁 | 生物辨識解鎖 | 生体認証でロック解除 | 생체 인증 잠금 해제 | Biometrisches Entsperren | Déverrouillage biométrique | Desbloqueo biométrico | Sblocco biometrico | Desbloqueio biométrico | Biyometrik kilit açma | Биометрическая разблокировка | Mở khóa bằng sinh trắc học | فتح القفل بالقياسات الحيوية |
| Face ID / Touch ID | 面容 ID / 触控 ID | Face ID / Touch ID | Face ID / Touch ID | Face ID / Touch ID | Face ID / Touch ID | Face ID / Touch ID | Face ID / Touch ID | Face ID / Touch ID | Face ID / Touch ID | Face ID / Touch ID | Face ID / Touch ID | Face ID / Touch ID | Face ID / Touch ID |
| backup（名词） / back up（动词） | 备份 | 備份 | バックアップ | 백업 | Backup / sichern | sauvegarde / sauvegarder | copia de seguridad / hacer una copia | backup / eseguire il backup | backup / fazer backup | yedek / yedekle | резервная копия / создать резервную копию | bản sao lưu / sao lưu | نسخة احتياطية / نسخ احتياطي |
| restore（从备份恢复） | 恢复 | 回復 | 復元 | 복원 | wiederherstellen | restaurer | restaurar | ripristinare | restaurar | geri yükle | восстановить | khôi phục | استعادة |
| import / export | 导入 / 导出 | 匯入 / 匯出 | 読み込む / 書き出す | 가져오기 / 내보내기 | importieren / exportieren | importer / exporter | importar / exportar | importare / esportare | importar / exportar | içe aktar / dışa aktar | импорт / экспорт | nhập / xuất | استيراد / تصدير |
| Overwrite restore / Append merge（导入方式） | 覆盖恢复 / 追加合并 | 覆蓋回復 / 附加合併 | 上書きして復元 / 追加して統合 | 덮어쓰기 복원 / 추가 병합 | Überschreiben / Hinzufügen | Restaurer en écrasant / Fusionner en ajoutant | Restaurar sobrescribiendo / Combinar añadiendo | Ripristina sovrascrivendo / Unisci aggiungendo | Restaurar sobrescrevendo / Mesclar adicionando | Üzerine yazarak geri yükle / Ekleyerek birleştir | Восстановить с заменой / Объединить с добавлением | Khôi phục ghi đè / Gộp bổ sung | استعادة مع الاستبدال / دمج بالإضافة |
| encrypted / plaintext | 加密 / 明文 | 加密 / 明文 | 暗号化された / 平文 | 암호화된 / 평문 | verschlüsselt / Klartext | chiffré / en clair | cifrado / texto sin cifrar | crittografato / in chiaro | criptografado / texto simples | şifreli / düz metin | зашифрованный / открытый текст | được mã hóa / văn bản thuần | مشفّر / نص عادي |
| iCloud Drive | iCloud 云盘（个别处写 iCloud Drive） | iCloud 雲碟 | iCloud Drive | iCloud Drive | iCloud Drive | iCloud Drive | iCloud Drive | iCloud Drive | iCloud Drive | iCloud Drive | iCloud Drive | iCloud Drive | iCloud Drive |
| Files（苹果“文件”App） | 文件 | 檔案 | ファイル | 파일 | Dateien | Fichiers | Archivos | File | Arquivos | Dosyalar | Файлы | Tệp | الملفات |
| On My iPhone（“文件”里的位置） | 我的 iPhone | 我的 iPhone | このiPhone内 | 나의 iPhone | Auf meinem iPhone | Sur mon iPhone | En mi iPhone | Sul mio iPhone | No Meu iPhone | iPhone'umda | На iPhone | Trên iPhone | على الـ iPhone |
| Downloads（安卓下载文件夹） | 下载 | 下載 | ダウンロード | 다운로드 | Downloads | Téléchargements | Descargas | Download | Downloads | İndirilenler | Загрузки | Tải xuống | التنزيلات |
| sandbox（App 沙盒） | 沙盒 | 沙箱 | サンドボックス | 샌드박스 | Sandbox | sandbox | entorno aislado (sandbox) | sandbox | sandbox | korumalı alan | песочница | hộp cát (sandbox) | بيئة معزولة |
| camera / photo library | 相机 / 相册 | 相機 / 照片圖庫 | カメラ / 写真ライブラリ | 카메라 / 사진 보관함 | Kamera / Fotomediathek | appareil photo / photothèque | cámara / fototeca | fotocamera / libreria foto | câmera / fototeca | kamera / fotoğraf arşivi | камера / медиатека | camera / thư viện ảnh | الكاميرا / مكتبة الصور |
| screenshot / screen recording | 截屏 / 录屏 | 截圖 / 螢幕錄影 | スクリーンショット / 画面収録 | 스크린샷 / 화면 기록 | Bildschirmfoto / Bildschirmaufnahme | capture d’écran / enregistrement de l’écran | captura de pantalla / grabación de pantalla | istantanea dello schermo / registrazione schermo | captura de tela / gravação de tela | ekran görüntüsü / ekran kaydı | снимок экрана / запись экрана | ảnh chụp màn hình / ghi màn hình | لقطة شاشة / تسجيل الشاشة |
| System（跟随系统：语言、外观） | 跟随系统 | 跟隨系統 | システムに合わせる | 시스템 설정 따르기 | Wie System | Comme le système | Según el sistema | Come il sistema | Igual ao sistema | Sistemle aynı | Как в системе | Theo hệ thống | حسب النظام |
| Appearance / Light / Dark | 外观 / 浅色 / 深色 | 外觀 / 淺色 / 深色 | 外観モード / ライト / ダーク | 화면 모드 / 라이트 / 다크 | Erscheinungsbild / Hell / Dunkel | Apparence / Clair / Sombre | Aspecto / Claro / Oscuro | Aspetto / Chiaro / Scuro | Aparência / Claro / Escuro | Görünüm / Açık / Koyu | Оформление / Светлое / Тёмное | Giao diện / Sáng / Tối | المظهر / فاتح / داكن |
| username | 用户名 / 账号 | 使用者名稱 | ユーザ名 | 사용자 이름 | Benutzername | nom d’utilisateur | nombre de usuario | nome utente | nome de usuário | kullanıcı adı | имя пользователя | tên người dùng | اسم المستخدم |
| website / URL | 网站 / 网址 | 網站 / 網址 | Webサイト / URL | 웹 사이트 / URL | Website / URL | site web / URL | sitio web / URL | sito web / URL | site / URL | web sitesi / URL | сайт / URL | trang web / URL | موقع الويب / URL |
| copied, auto-clears in 30 s | 已复制，30 秒后自动清除 | 已拷貝，30 秒後自動清除 | コピーしました（30秒後に消去） | 복사됨(30초 후 자동 삭제) | Kopiert, wird nach 30 s gelöscht | Copié, effacé dans 30 s | Copiado, se borra en 30 s | Copiato, si cancella tra 30 s | Copiado, apagado em 30 s | Kopyalandı, 30 sn sonra silinir | Скопировано, очистится через 30 с | Đã sao chép, tự xóa sau 30 giây | تم النسخ، يُمسح بعد 30 ث |
| pair / unpair（设备配对） | 配对 / 解除配对 | 配對 / 取消配對 | ペアリング / ペアリングを解除 | 페어링 / 페어링 해제 | koppeln / entkoppeln | jumeler / déjumeler | enlazar / desenlazar | abbinare / annullare l’abbinamento | emparelhar / desemparelhar | eşle / eşlemeyi kaldır | создать пару / разорвать пару | ghép đôi / hủy ghép đôi | إقران / إلغاء الاقتران |
| paired devices | 已配对的设备 | 已配對的裝置 | ペアリング済みのデバイス | 페어링된 기기 | gekoppelte Geräte | appareils jumelés | dispositivos enlazados | dispositivi abbinati | dispositivos emparelhados | eşlenmiş aygıtlar | устройства в паре | thiết bị đã ghép đôi | الأجهزة المقترنة |
| sync（名词 / 动词） | 同步 | 同步 | 同期 / 同期する | 동기화 / 동기화하다 | Synchronisierung / synchronisieren | synchronisation / synchroniser | sincronización / sincronizar | sincronizzazione / sincronizzare | sincronização / sincronizar | eşzamanlama / eşzamanla | синхронизация / синхронизировать | đồng bộ | مزامنة / زامن |
| merge（合并密码库） | 合并 | 合併 | 統合 | 병합 | zusammenführen | fusionner | combinar | unire | mesclar | birleştir | объединить | gộp | دمج |
| undo | 撤销 | 還原 | 取り消す | 실행 취소 | widerrufen | annuler | deshacer | annullare | desfazer | geri al | отменить | hoàn tác | تراجع |
| snapshot（合并前的快照） | 快照 | 快照 | スナップショット | 스냅샷 | Schnappschuss | instantané | instantánea | istantanea | captura instantânea | anlık görüntü | моментальная копия | ảnh chụp nhanh | لقطة سريعة |
| clipboard | 剪贴板 | 剪貼板 | クリップボード | 클립보드 | Zwischenablage | presse-papiers | portapapeles | appunti | Área de Transferência | pano | буфер обмена | bảng nhớ tạm | الحافظة |
| paste | 粘贴 | 貼上 | ペースト | 붙여넣기 | einsetzen | coller | pegar | incollare | colar | yapıştır | вставить | dán | لصق |
| clipboard sync（开关） | 剪贴板同步 | 剪貼板同步 | クリップボード同期 | 클립보드 동기화 | Zwischenablage synchronisieren | Synchro du presse-papiers | Sincronización del portapapeles | Sincronizzazione appunti | Sincronização da Área de Transferência | Pano eşzamanlama | Синхронизация буфера обмена | Đồng bộ bảng nhớ tạm | مزامنة الحافظة |
| nearby computers | 附近的电脑 | 附近的電腦 | 近くのコンピュータ | 근처 컴퓨터 | Computer in der Nähe | ordinateurs à proximité | ordenadores cercanos | computer nelle vicinanze | computadores por perto | yakındaki bilgisayarlar | компьютеры рядом | máy tính ở gần | أجهزة الكمبيوتر القريبة |
| computer / phone | 电脑 / 手机 | 電腦 / 手機 | コンピュータ / スマートフォン | 컴퓨터 / 휴대폰 | Computer / Handy | ordinateur / téléphone | ordenador / teléfono | computer / telefono | computador / celular | bilgisayar / telefon | компьютер / телефон | máy tính / điện thoại | الكمبيوتر / الهاتف |
| Local Network（系统权限名） | 本地网络 | 區域網路 | ローカルネットワーク | 로컬 네트워크 | Lokales Netzwerk | Réseau local | Red local | Rete locale | Rede Local | Yerel Ağ | Локальная сеть | Mạng cục bộ | الشبكة المحلية |
| same Wi-Fi | 同一个 Wi-Fi | 同一個 Wi-Fi | 同じ Wi-Fi | 같은 Wi-Fi | dasselbe WLAN | le même réseau Wi-Fi | la misma red Wi-Fi | la stessa rete Wi-Fi | a mesma rede Wi-Fi | aynı Wi-Fi ağı | одна сеть Wi-Fi | cùng mạng Wi-Fi | شبكة Wi-Fi نفسها |
| System Settings（macOS） | 系统设置 | 系統設定 | システム設定 | 시스템 설정 | Systemeinstellungen | Réglages Système | Ajustes del Sistema | Impostazioni di Sistema | Ajustes do Sistema | Sistem Ayarları | Системные настройки | Cài đặt hệ thống | إعدادات النظام |
| Privacy & Security（macOS 设置项） | 隐私与安全性 | 隱私權與安全性 | プライバシーとセキュリティ | 개인정보 보호 및 보안 | Datenschutz & Sicherheit | Confidentialité et sécurité | Privacidad y seguridad | Privacy e sicurezza | Privacidade e Segurança | Gizlilik ve Güvenlik | Конфиденциальность и безопасность | Quyền riêng tư & Bảo mật | الخصوصية والأمن |
| Paste from Other Apps（macOS 设置项） | 从其他 App 粘贴 | 從其他 App 貼上 | ほかのアプリからペースト | 다른 앱에서 붙여넣기 | Aus anderen Apps einsetzen | Coller depuis d’autres apps | Pegar desde otras apps | Incolla da altre app | Colar de Outros Apps | Diğer Uygulamalardan Yapıştır | Вставка из других приложений | Dán từ các ứng dụng khác | اللصق من تطبيقات أخرى |
| menu bar（macOS） | 菜单栏 | 選單列 | メニューバー | 메뉴 막대 | Menüleiste | barre des menus | barra de menús | barra dei menu | barra de menus | menü çubuğu | строка меню | thanh menu | شريط القوائم |
| quick panel（菜单栏小窗） | 小窗 | 小視窗 | クイックパネル | 빠른 패널 | Schnellfenster | fenêtre rapide | ventana rápida | finestra rapida | janela rápida | hızlı panel | быстрое окно | cửa sổ nhanh | اللوحة السريعة |
| keyboard shortcut | 快捷键 | 快速鍵 | ショートカット | 단축키 | Tastaturkurzbefehl | raccourci clavier | atajo de teclado | scorciatoia da tastiera | atalho de teclado | kestirme | сочетание клавиш | phím tắt | اختصار |
| flashlight | 闪光灯 | 手電筒 | フラッシュライト | 손전등 | Taschenlampe | lampe torche | linterna | torcia | lanterna | el feneri | фонарик | đèn pin | ضوء الفلاش |
| device | 设备 | 裝置 | デバイス | 기기 | Gerät | appareil | dispositivo | dispositivo | dispositivo | aygıt | устройство | thiết bị | جهاز |
| remove（移除设备，不是删除数据） | 移除 | 移除 | 削除 | 제거 | entfernen | retirer | quitar | rimuovere | remover | kaldır | удалить | gỡ | إزالة |
| guest network | 访客网络 | 訪客網路 | ゲストネットワーク | 방문자 네트워크 | Gastnetzwerk | réseau invité | red de invitados | rete ospite | rede de convidados | konuk ağı | гостевая сеть | mạng khách | شبكة الضيوف |
| Allow（系统权限选项） | 允许 | 允許 | 許可 | 허용 | Erlauben | Autoriser | Permitir | Consenti | Permitir | İzin Ver | Разрешить | Cho phép | السماح |
| QR code | 二维码 | QR 碼 | QR コード | QR 코드 | QR-Code | QR code | código QR | codice QR | código QR | QR kodu | QR-код | mã QR | رمز QR |
| password history | 密码历史 | 密碼記錄 | パスワードの履歴 | 비밀번호 기록 | Passwortverlauf | historique des mots de passe | historial de contraseñas | cronologia password | histórico de senhas | parola geçmişi | история паролей | lịch sử mật khẩu | سجل كلمات المرور |
| window（macOS） | 窗口 | 視窗 | ウインドウ | 윈도우 | Fenster | fenêtre | ventana | finestra | janela | pencere | окно | cửa sổ | نافذة |
| click / tap | 点按（电脑）/ 点（手机） | 按一下 / 點 | クリック / タップ | 클릭 / 탭 | klicken / tippen | cliquer / toucher | hacer clic / tocar | fare clic / toccare | clicar / tocar | tıklayın / dokunun | нажать / нажать | bấm / chạm | انقر / اضغط |

术语表里的词是规定写法；照规定写读起来别扭时，可以调整词形（变格、单复数、大小写），但不能换成同义词。认为某个词不是该语言苹果官方用法时，在汇报里提出来，由维护者改表后统一替换。
