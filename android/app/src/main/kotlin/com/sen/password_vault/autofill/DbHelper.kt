package com.sen.password_vault.autofill

import android.content.Context
import android.util.Base64
import android.util.Log
import androidx.security.crypto.EncryptedSharedPreferences
import androidx.security.crypto.MasterKey
import net.zetetic.database.sqlcipher.SQLiteDatabase
import org.json.JSONObject
import java.io.File
import javax.crypto.Cipher
import javax.crypto.spec.GCMParameterSpec
import javax.crypto.spec.SecretKeySpec

private const val TAG = "PV_DbHelper"

/** 自动填充凭据 */
data class Credential(
    val id: String,
    val title: String,
    val username: String,
    val password: String,
    val urls: List<String>,
)

/**
 * 直接读取加密数据库，供 AutofillService 使用（不启动 Flutter Engine）。
 *
 * 密钥来源：flutter_secure_storage 写入的 EncryptedSharedPreferences
 *   - "vault_master_key.db"    → SQLCipher DB key（hex 字符串）
 *   - "vault_master_key.field" → AES-256-GCM 字段解密 key（Base64）
 *
 * 数据库路径：<filesDir>/vault.db（与 path_provider getApplicationSupportDirectory() 一致）
 */
class DbHelper(private val context: Context) {

    // ── 密钥读取 ──────────────────────────────────────────────────

    /**
     * 从 EncryptedSharedPreferences 读取 flutter_secure_storage 写入的密钥。
     * 若用户未启用生物识别（密钥不存在）则返回 null。
     */
    private fun readKeys(): Pair<String, ByteArray>? {
        return try {
            val masterKey = MasterKey.Builder(context)
                .setKeyScheme(MasterKey.KeyScheme.AES256_GCM)
                .build()

            // flutter_secure_storage EncryptedSharedPreferences 文件名
            val prefs = EncryptedSharedPreferences.create(
                context,
                "FlutterSecureStorage",
                masterKey,
                EncryptedSharedPreferences.PrefKeyEncryptionScheme.AES256_SIV,
                EncryptedSharedPreferences.PrefValueEncryptionScheme.AES256_GCM,
            )

            val dbKeyHex = prefs.getString("vault_master_key.db", null) ?: return null
            val fieldKeyB64 = prefs.getString("vault_master_key.field", null) ?: return null
            val fieldKey = Base64.decode(fieldKeyB64, Base64.DEFAULT)

            Pair(dbKeyHex, fieldKey)
        } catch (e: Exception) {
            Log.w(TAG, "readKeys failed: ${e.message}")
            null
        }
    }

    // ── AES-256-GCM 解密 ──────────────────────────────────────────

    /**
     * 解密 FieldEncryptor（Dart）产生的密文。
     *
     * 存储格式：base64(iv[12] + ciphertext + mac[16])
     * Android Cipher 解密时输入 = ciphertext + mac（两者连续）
     */
    private fun decryptField(encryptedBase64: String, fieldKey: ByteArray): String {
        val combined = Base64.decode(encryptedBase64, Base64.DEFAULT)
        if (combined.size < 12 + 16) throw IllegalArgumentException("ciphertext too short")

        val nonce = combined.copyOfRange(0, 12)
        // ciphertext + mac（Android GCM 解密时将 tag 附在密文末尾）
        val ciphertextWithTag = combined.copyOfRange(12, combined.size)

        val cipher = Cipher.getInstance("AES/GCM/NoPadding")
        val keySpec = SecretKeySpec(fieldKey, "AES")
        val paramSpec = GCMParameterSpec(128, nonce)
        cipher.init(Cipher.DECRYPT_MODE, keySpec, paramSpec)

        return String(cipher.doFinal(ciphertextWithTag), Charsets.UTF_8)
    }

    // ── 数据库查询 ─────────────────────────────────────────────────

    /**
     * 查找与当前请求匹配的凭据。
     *
     * 匹配逻辑（按优先级）：
     * 1. [webDomain] 不为 null：先从 URL 列表中匹配域名，再以 title 兜底
     * 2. [packageName] 不为 null：匹配 title/subtitle 含包名关键词的条目
     * 3. 若均无匹配：返回全部 login 条目（让用户手动选择）
     *
     * @param packageName 宿主应用包名
     * @param webDomain   浏览器中当前页面的域名（Native App 时为 null）
     */
    fun findCredentials(packageName: String?, webDomain: String?): List<Credential> {
        val (dbKeyHex, fieldKey) = readKeys() ?: return emptyList()

        val dbFile = File(context.filesDir, "vault.db")
        if (!dbFile.exists()) return emptyList()

        System.loadLibrary("sqlcipher")

        return try {
            val db = SQLiteDatabase.openDatabase(
                dbFile.absolutePath,
                dbKeyHex,                    // SQLCipher key（raw hex）
                null,
                SQLiteDatabase.OPEN_READONLY,
                null,
                null,
            )

            db.use {
                // 只查 type=0（login）且 encrypted_data 非空的条目
                val cursor = db.rawQuery(
                    "SELECT id, title, subtitle, encrypted_data FROM vault_items WHERE type = 0 AND encrypted_data != '' ORDER BY updated_at DESC",
                    null,
                )

                val all = mutableListOf<Credential>()
                cursor.use {
                    while (cursor.moveToNext()) {
                        val id = cursor.getString(0)
                        val title = cursor.getString(1) ?: ""
                        val subtitle = cursor.getString(2) ?: ""
                        val encData = cursor.getString(3) ?: continue

                        val cred = tryParseCredential(id, title, subtitle, encData, fieldKey)
                            ?: continue
                        all.add(cred)
                    }
                }

                filterAndRank(all, packageName, webDomain)
            }
        } catch (e: Exception) {
            Log.e(TAG, "DB query failed: ${e.message}")
            emptyList()
        }
    }

    private fun tryParseCredential(
        id: String,
        title: String,
        subtitle: String,
        encData: String,
        fieldKey: ByteArray,
    ): Credential? {
        return try {
            val json = JSONObject(decryptField(encData, fieldKey))
            val username = json.optString("username", subtitle)
            val password = json.optString("password", "")
            if (password.isBlank()) return null   // 无密码的条目跳过

            val urlsJson = json.optJSONArray("urls")
            val urls = buildList {
                if (urlsJson != null) {
                    for (i in 0 until urlsJson.length()) {
                        val u = urlsJson.optString(i)
                        if (u.isNotBlank()) add(u)
                    }
                }
            }
            Credential(id, title, username, password, urls)
        } catch (e: Exception) {
            Log.w(TAG, "Failed to decrypt item $id: ${e.message}")
            null
        }
    }

    /**
     * 将凭据按相关性排序并过滤：
     * - 精确匹配（URL 域名 / 包名）排最前
     * - 无匹配时返回全部（最多 10 条）
     */
    private fun filterAndRank(
        all: List<Credential>,
        packageName: String?,
        webDomain: String?,
    ): List<Credential> {
        val exact = mutableListOf<Credential>()
        val rest = mutableListOf<Credential>()

        val searchDomain = webDomain?.removePrefix("www.")?.lowercase()
        val searchPkg = packageName?.lowercase()

        for (cred in all) {
            val matched = when {
                searchDomain != null -> cred.urls.any { url ->
                    url.lowercase().contains(searchDomain)
                } || cred.title.lowercase().contains(searchDomain)

                searchPkg != null -> {
                    val appName = searchPkg.substringAfterLast(".")
                    cred.title.lowercase().contains(appName) ||
                        cred.urls.any { it.lowercase().contains(appName) }
                }

                else -> false
            }
            if (matched) exact.add(cred) else rest.add(cred)
        }

        // 若无精确匹配，返回全部（让用户自己选），上限 10 条
        return if (exact.isNotEmpty()) exact.take(5)
        else rest.take(10)
    }
}
