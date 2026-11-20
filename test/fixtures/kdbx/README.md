# KeePass 测试样本

来自 kdbxweb（https://github.com/keeweb/kdbxweb ，`resources/` 目录），MIT 许可，许可证原文见同目录 `LICENSE`。
都是 KeePass / KeePassXC 实际写出的文件，用来核对 `.kdbx` 的读取，没有改动过。

| 文件 | 主密码 | 密钥文件 | 格式 |
|---|---|---|---|
| demo.kdbx | demo | demo.key（XML 1.0） | KDBX 3.1，AES-KDF，AES-256 |
| AesChaCha.kdbx | demo | demo.key | KDBX 3.1，AES-KDF，ChaCha20 |
| Argon2.kdbx | demo | demo.key | KDBX 4.0，Argon2d，AES-256 |
| Argon2ChaCha.kdbx | demo | demo.key | KDBX 4.0，Argon2d，ChaCha20 |
| Argon2id.kdbx | demo | demo.key | KDBX 4.0，Argon2id，AES-256 |
| KDBX4.1.kdbx | test | 无 | KDBX 4.1，AES-KDF |
| EmptyPass.kdbx | 空密码 | 无 | KDBX 3.1 |
| NoPassWithKeyFile.kdbx | 不设密码 | NoPassWithKeyFile.key | KDBX 3.1 |
| Key32.kdbx | test | Key32.key（32 字节原始） | KDBX 3.1 |
| Key64.kdbx | test | Key64.key（64 个十六进制字符） | KDBX 3.1 |
| KeyV2.kdbx | 不设密码 | KeyV2.keyx（XML 2.0） | KDBX 3.1 |
| KeyWithBom.kdbx | test | KeyWithBom.key（带 BOM 的 XML） | KDBX 3.1 |
| binkey.kdbx | test | binkey.key（任意文件，取 SHA-256） | KDBX 3.1 |
| cyrillic.kdbx | пароль | 无 | KDBX 3.1，不压缩 |
| demo.xml | — | — | KeePass 的「KeePass XML (2.x)」导出 |
