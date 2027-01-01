package com.asen.password.autofill

import android.content.Context
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import android.util.Log
import androidx.security.crypto.EncryptedSharedPreferences
import androidx.security.crypto.MasterKey
import com.asen.password.BiometricEnrollment
import net.zetetic.database.sqlcipher.SQLiteDatabase
import org.json.JSONObject
import java.io.File
import javax.crypto.Cipher
import javax.crypto.spec.GCMParameterSpec
import javax.crypto.spec.SecretKeySpec

private const val TAG = "PV_DbHelper"

/** 要填的是密码还是一次性验证码 */
enum class FillKind { PASSWORD, ONE_TIME_CODE }

/** 下拉列表里的候选项：只有标题和用户名，不含密码 */
data class Candidate(
    val id: String,
    val title: String,
    val username: String,
)

/** 认证通过后才取出的凭据 */
data class Credential(
    val username: String,
    /** 只有验证码的条目没有密码，是空串 */
    val password: String,
    /** 条目的验证码配置，没有或密钥不合法时为 null */
    val totp: TotpConfig?,
)

/**
 * 直接读取加密数据库，供自动填充使用（不启动 Flutter Engine）。
 *
 * 密钥是用户开启生物识别解锁时，flutter_secure_storage 写进 EncryptedSharedPreferences 的：
 *   - "vault_master_key.db"    → SQLCipher 原始密钥（hex）
 *   - "vault_master_key.field" → AES-256-GCM 字段密钥（Base64）
 * 没开生物识别就没有这两个密钥，自动填充不可用。
 *
 * 数据库路径：<filesDir>/vault.db（与 path_provider getApplicationSupportDirectory() 一致）
 */
class DbHelper(private val context: Context) {

    // ── 密钥读取 ──────────────────────────────────────────────────

    private class Keys(val dbKeyHex: String, val fieldKey: ByteArray)

    private fun readKeys(): Keys? {
        return try {
            // 和 flutter_secure_storage 9.x 建主密钥的参数一致
            val masterKey = MasterKey.Builder(context)
                .setKeyGenParameterSpec(
                    KeyGenParameterSpec.Builder(
                        MasterKey.DEFAULT_MASTER_KEY_ALIAS,
                        KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT,
                    )
                        .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                        .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                        .setKeySize(256)
                        .build(),
                )
                .build()

            val prefs = EncryptedSharedPreferences.create(
                context,
                SECURE_PREFS_NAME,
                masterKey,
                EncryptedSharedPreferences.PrefKeyEncryptionScheme.AES256_SIV,
                EncryptedSharedPreferences.PrefValueEncryptionScheme.AES256_GCM,
            )

            // flutter_secure_storage 存的键名带固定前缀
            val dbKeyHex = prefs.getString("${SECURE_KEY_PREFIX}_vault_master_key.db", null)
                ?: return null
            val fieldKeyB64 = prefs.getString("${SECURE_KEY_PREFIX}_vault_master_key.field", null)
                ?: return null
            // 开启后又新录了指纹或面容：不给用，打开主 App 时会删掉密钥（session_manager.dart）
            val enrollment =
                prefs.getString("${SECURE_KEY_PREFIX}_vault_master_key.enrollment", null)
            if (enrollment != null) {
                val current = BiometricEnrollment.current()
                if (current != null && current != enrollment) return null
            }
            Keys(dbKeyHex, Base64.decode(fieldKeyB64, Base64.DEFAULT))
        } catch (e: Exception) {
            Log.w(TAG, "readKeys failed: ${e.javaClass.simpleName}")
            null
        }
    }

    // ── AES-256-GCM 解密 ──────────────────────────────────────────

    /** 解密 FieldEncryptor（Dart）的密文：base64(iv[12] + ciphertext + mac[16]) */
    private fun decryptField(encryptedBase64: String, fieldKey: ByteArray): String {
        val combined = Base64.decode(encryptedBase64, Base64.DEFAULT)
        if (combined.size < 12 + 16) throw IllegalArgumentException("ciphertext too short")

        val nonce = combined.copyOfRange(0, 12)
        val ciphertextWithTag = combined.copyOfRange(12, combined.size)

        val cipher = Cipher.getInstance("AES/GCM/NoPadding")
        cipher.init(
            Cipher.DECRYPT_MODE,
            SecretKeySpec(fieldKey, "AES"),
            GCMParameterSpec(128, nonce),
        )
        return String(cipher.doFinal(ciphertextWithTag), Charsets.UTF_8)
    }

    // ── 数据库查询 ─────────────────────────────────────────────────

    private class Row(
        val id: String,
        val title: String,
        val username: String,
        val password: String,
        val totp: TotpConfig?,
        val urls: List<String>,
    )

    /**
     * 只把网址和请求方对得上的登录条目列出来：网页按域名（含子域名），App 按
     * `androidapp://包名`。对不上就什么都不给，不能把全部密码列给任意 App。
     *
     * 每条都要解密，条目多时比较慢：要在后台线程调用，[isCanceled] 返回 true 就提前结束。
     */
    fun findCandidates(
        packageName: String,
        webDomain: String?,
        kind: FillKind,
        isCanceled: () -> Boolean,
    ): List<Candidate> =
        readMatching(packageName, webDomain, kind, null, isCanceled)
            .map { Candidate(it.id, it.title, it.username) }

    /** 认证通过后取凭据，再核对一次条目确实和请求方匹配。 */
    fun loadCredential(
        id: String,
        packageName: String,
        webDomain: String?,
        kind: FillKind,
    ): Credential? =
        readMatching(packageName, webDomain, kind, id)
            .firstOrNull()
            ?.let { Credential(it.username, it.password, it.totp) }

    private fun readMatching(
        packageName: String,
        webDomain: String?,
        kind: FillKind,
        onlyId: String?,
        isCanceled: () -> Boolean = { false },
    ): List<Row> {
        val keys = readKeys() ?: return emptyList()
        val dbFile = File(context.filesDir, "vault.db")
        if (!dbFile.exists()) return emptyList()

        System.loadLibrary("sqlcipher")

        return try {
            // Dart 侧用 PRAGMA key = "x'<hex>'" 打开，这里也要按原始密钥传，
            // 直接传 hex 会被当成口令再做一遍密钥派生
            val db = SQLiteDatabase.openDatabase(
                dbFile.absolutePath,
                "x'${keys.dbKeyHex}'",
                null,
                SQLiteDatabase.OPEN_READONLY,
                null,
                null,
            )
            db.use {
                val sql = buildString {
                    append("SELECT id, title, subtitle, encrypted_data FROM vault_items ")
                    append("WHERE type = 0 AND deleted_at IS NULL AND encrypted_data != '' ")
                    if (onlyId != null) append("AND id = ? ")
                    append("ORDER BY updated_at DESC")
                }
                val args: Array<String>? = onlyId?.let { arrayOf(it) }
                val rows = mutableListOf<Row>()
                db.rawQuery(sql, args).use { cursor ->
                    while (rows.size < MAX_CANDIDATES && !isCanceled() && cursor.moveToNext()) {
                        val row = parseRow(
                            id = cursor.getString(0),
                            title = cursor.getString(1) ?: "",
                            subtitle = cursor.getString(2) ?: "",
                            encData = cursor.getString(3) ?: continue,
                            fieldKey = keys.fieldKey,
                            kind = kind,
                        ) ?: continue
                        if (UrlMatcher.matches(row.urls, packageName, webDomain)) rows.add(row)
                    }
                }
                rows
            }
        } catch (e: Exception) {
            Log.e(TAG, "DB query failed: ${e.javaClass.simpleName}")
            emptyList()
        } finally {
            keys.fieldKey.fill(0)
        }
    }

    private fun parseRow(
        id: String,
        title: String,
        subtitle: String,
        encData: String,
        fieldKey: ByteArray,
        kind: FillKind,
    ): Row? {
        return try {
            val login = LoginFields.parse(decryptField(encData, fieldKey))
            when (kind) {
                FillKind.PASSWORD -> if (login.password.isBlank()) return null
                // 没有密码、只有验证码的条目也能用；密钥不合法的不能用
                FillKind.ONE_TIME_CODE -> if (login.totp == null) return null
            }
            Row(id, title, login.username ?: subtitle, login.password, login.totp, login.urls)
        } catch (e: Exception) {
            Log.w(TAG, "Failed to decrypt an item: ${e.javaClass.simpleName}")
            null
        }
    }

    private companion object {
        const val SECURE_PREFS_NAME = "FlutterSecureStorage"
        const val SECURE_KEY_PREFIX =
            "VGhpcyBpcyB0aGUgcHJlZml4IGZvciBhIHNlY3VyZSBzdG9yYWdlCg"
        const val MAX_CANDIDATES = 20
    }
}

/** 登录条目解密后的 JSON 里自动填充要用的字段 */
internal class LoginFields(
    val username: String?,
    /** 没有密码时是空串 */
    val password: String,
    /** 没有验证码或密钥不合法时为 null */
    val totp: TotpConfig?,
    val urls: List<String>,
) {
    companion object {
        fun parse(plainJson: String): LoginFields {
            val json = JSONObject(plainJson)
            // 主 App 把没填的字段存成 JSON 的 null。不能用 optString：它会读成字符串 "null"，
            // 既会当成密码填出去，又恰好是合法的 Base32 密钥，能算出假的验证码
            fun text(name: String) = json.opt(name) as? String
            val urls = json.optJSONArray("urls")
            return LoginFields(
                username = text("username"),
                password = text("password").orEmpty(),
                totp = text("totp")?.let { TotpConfig.parse(it) },
                urls = List(urls?.length() ?: 0) { urls?.opt(it) as? String }
                    .filterNotNull()
                    .filter { it.isNotBlank() },
            )
        }
    }
}

/**
 * 条目网址和自动填充请求方的匹配规则。主机名的规则和 credential_identity_sync.dart 的
 * `autofillHost`、iOS 的 `LoginMatcher` 一致，共用样例 test/fixtures/autofill/host_vectors.json。
 *
 * webDomain 不为 null 就是网页，只按域名匹配；必须已由调用方按 [TrustedBrowsers] 核对过。
 * 为 null 是 App 自己的界面，只按 `androidapp://包名` 匹配。
 */
internal object UrlMatcher {

    fun matches(urls: List<String>, packageName: String, webDomain: String?): Boolean {
        if (webDomain != null) {
            val domain = normalizeHost(webDomain) ?: return false
            // 网页：保存的主机名和当前域名相同，或当前域名是它的子域名
            return urls.any { url ->
                val host = hostOf(url) ?: return@any false
                domain == host || domain.endsWith(".$host")
            }
        }
        val app = "androidapp://${packageName.lowercase()}"
        return urls.any { it.trim().lowercase().trimEnd('/') == app }
    }

    fun hostOf(url: String): String? {
        val s = url.trim()
        // Android App，不是网站。`android://签名@包名/` 是 Chrome 导出的写法
        if (s.startsWith("androidapp://", ignoreCase = true) ||
            s.startsWith("android://", ignoreCase = true)
        ) {
            return null
        }
        // 只认开头的 scheme：查询参数里可能也有网址（example.com/login?next=https://…）
        val authority = s.replaceFirst(schemePrefix, "")
            // 反斜杠和浏览器一样当成 /，不然 https://a.com\@b.com 会被认成 b.com
            .substringBefore('/').substringBefore('\\').substringBefore('?').substringBefore('#')
            .substringAfterLast('@')
        // IPv6 字面量没有域名可比
        if (authority.startsWith("[")) return null
        return normalizeHost(authority.substringBeforeLast(':'))
    }

    private val schemePrefix = Regex("^[a-zA-Z][a-zA-Z0-9+.\\-]*://")

    private fun normalizeHost(host: String): String? {
        val h = host.trim().lowercase().trimEnd('.').removePrefix("www.")
        // 至少要有一个点，避免 "com" 这种保存值匹配所有网站
        return if (h.contains('.')) h else null
    }
}
