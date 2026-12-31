package com.asen.password

import android.os.Build
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyPermanentlyInvalidatedException
import android.security.keystore.KeyProperties
import android.util.Log
import java.security.KeyStore
import java.util.UUID
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey

/**
 * 系统里录入的指纹、面容有没有变过。
 *
 * Android 不告诉应用录入了哪些，只会在新录一个或者全部删掉时，让设了
 * setInvalidatedByBiometricEnrollment 的 Keystore 密钥永久失效。所以建一把这样的密钥，
 * 名字里带随机 ID：失效了就换一把新的，ID 跟着变。这把密钥不用来加密任何东西。
 *
 * 只对安全等级为 strong 的生物识别有效，只有普通人脸识别的设备建不出这种密钥。
 */
object BiometricEnrollment {
    private const val TAG = "PV_BiometricEnrollment"
    private const val KEYSTORE = "AndroidKeyStore"
    private const val ALIAS_PREFIX = "vault_biometric_enrollment."

    /**
     * 现在这把密钥的 ID，取不到时返回 null，不代表变过。
     * 要访问 Keystore，比较慢，不在主线程调用。
     */
    @Synchronized
    fun current(): String? {
        return try {
            val store = KeyStore.getInstance(KEYSTORE).apply { load(null) }
            val (invalid, valid) = store.aliases().toList()
                .filter { it.startsWith(ALIAS_PREFIX) }
                .partition { isInvalidated(store, it) }
            val alias = valid.firstOrNull() ?: create()
            // 先有了新的再删旧的：中途被杀的话，下次还认得出旧的已经失效
            invalid.forEach(store::deleteEntry)
            alias.removePrefix(ALIAS_PREFIX)
        } catch (e: Exception) {
            Log.w(TAG, "read enrollment failed: ${e.javaClass.simpleName}")
            null
        }
    }

    /** 只有系统明确说失效了才算，其他错误照原样抛出 */
    private fun isInvalidated(store: KeyStore, alias: String): Boolean =
        try {
            val key = store.getKey(alias, null) as SecretKey
            Cipher.getInstance("AES/GCM/NoPadding").init(Cipher.ENCRYPT_MODE, key)
            false
        } catch (e: Exception) {
            // 有的版本在 getKey 里就发现失效，包在 UnrecoverableKeyException 里
            if (generateSequence<Throwable>(e) { it.cause }
                    .none { it is KeyPermanentlyInvalidatedException }
            ) {
                throw e
            }
            true
        }

    private fun create(): String {
        val alias = ALIAS_PREFIX + UUID.randomUUID()
        val spec = KeyGenParameterSpec.Builder(alias, KeyProperties.PURPOSE_ENCRYPT)
            .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
            .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
            .setKeySize(256)
            .setUserAuthenticationRequired(true)
            .setInvalidatedByBiometricEnrollment(true)
            .apply {
                // Android 10 默认就是每次都要 strong 生物识别
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                    setUserAuthenticationParameters(0, KeyProperties.AUTH_BIOMETRIC_STRONG)
                }
            }
            .build()
        KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, KEYSTORE)
            .apply { init(spec) }
            .generateKey()
        return alias
    }
}
