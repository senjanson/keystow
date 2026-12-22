package com.asen.password.autofill

import java.nio.ByteBuffer
import java.nio.charset.CharacterCodingException
import java.util.Locale
import javax.crypto.Mac
import javax.crypto.spec.SecretKeySpec

/**
 * 一个 TOTP 配置：密钥加算法、位数、周期。解析规则和算法与 totp.dart 的 `TotpConfig` 一致，
 * 两边靠 test/fixtures/autofill/totp_vectors.json 对齐，改一边要改另一边。
 *
 * 条目里的 totp 字段有两种存法：纯 Base32 密钥（默认 SHA1/6 位/30 秒），或完整的
 * `otpauth://totp/...` URI。格式不对、参数不支持时 [parse] 返回 null，不会算出错误的验证码。
 */
class TotpConfig private constructor(
    private val key: ByteArray,
    val algorithm: Algorithm,
    val digits: Int,
    /** 秒 */
    val period: Long,
) {
    enum class Algorithm(val macName: String) {
        SHA1("HmacSHA1"),
        SHA256("HmacSHA256"),
        SHA512("HmacSHA512"),
    }

    /** [timeMs]（Unix 毫秒）时刻的验证码，前面补零。 */
    fun code(timeMs: Long): String {
        val counter = timeMs / 1000 / period
        val mac = Mac.getInstance(algorithm.macName)
        mac.init(SecretKeySpec(key, algorithm.macName))
        val hash = mac.doFinal(ByteBuffer.allocate(8).putLong(counter).array())
        // RFC 4226 的动态截断
        val offset = hash.last().toInt() and 0x0f
        val binary = (ByteBuffer.wrap(hash, offset, 4).int and 0x7fffffff).toLong()
        val modulus = (0 until digits).fold(1L) { result, _ -> result * 10 }
        return (binary % modulus).toString().padStart(digits, '0')
    }

    /** 当前验证码还能用多少秒。 */
    fun secondsLeft(timeMs: Long): Long = period - (timeMs / 1000) % period

    companion object {
        fun parse(raw: String): TotpConfig? {
            val value = raw.trim(::isSpace)
            if (!value.lowercase(Locale.ROOT).startsWith("otpauth:")) {
                val key = decodeSecret(value) ?: return null
                return TotpConfig(key, Algorithm.SHA1, digits = 6, period = 30)
            }

            val params = totpParameters(value) ?: return null
            val key = decodeSecret(params["secret"] ?: return null) ?: return null
            val algorithm = when (params["algorithm"]?.uppercase(Locale.ROOT)) {
                null, "SHA1" -> Algorithm.SHA1
                "SHA256" -> Algorithm.SHA256
                "SHA512" -> Algorithm.SHA512
                else -> return null
            }
            val digits = integer(params["digits"] ?: "6")?.takeIf { it in 1..10 } ?: return null
            val period = integer(params["period"] ?: "30")?.takeIf { it > 0 } ?: return null
            return TotpConfig(key, algorithm, digits.toInt(), period)
        }

        /** Dart 的 `trim()` 和正则 `\s` 认的空白，包括网页上复制来的不换行空格。 */
        private fun isSpace(c: Char): Boolean =
            c in '\u0009'..'\u000d' || c == '\u2028' || c == '\u2029' || c == '\ufeff' ||
                Character.getType(c) == Character.SPACE_SEPARATOR.toInt()

        /**
         * `otpauth://totp/标签?参数` 里的参数，不是这种 URI 时返回 null。自己拆而不用
         * `android.net.Uri`：重复参数取哪个、编码不合法时怎么办都和 Dart 不一样。
         */
        private fun totpParameters(uri: String): Map<String, String>? {
            val rest = uri.substring("otpauth:".length).substringBefore('#')
            if (!rest.startsWith("//") || '?' !in rest) return null
            val type = rest.substring(2).substringBefore('?').substringBefore('/')
            if (type.lowercase(Locale.ROOT) != "totp") return null

            val params = mutableMapOf<String, String>()
            for (pair in rest.substringAfter('?').split('&')) {
                if (pair.isEmpty()) continue
                val name = decodeQuery(pair.substringBefore('=')) ?: return null
                val value = decodeQuery(pair.substringAfter('=', "")) ?: return null
                // 重复的参数后面的算数
                params[name] = value
            }
            return params
        }

        /**
         * 查询串解码：`+` 是空格，`%XX` 是字节，落单的 `%` 原样留着。解出来不是 UTF-8 时
         * 返回 null。
         */
        private fun decodeQuery(text: String): String? {
            val input = text.toByteArray(Charsets.UTF_8)
            val output = ByteBuffer.allocate(input.size)
            var i = 0
            while (i < input.size) {
                val high = if (input[i] == '%'.code.toByte()) hexValue(input.getOrNull(i + 1)) else -1
                val low = if (high >= 0) hexValue(input.getOrNull(i + 2)) else -1
                if (low >= 0) {
                    output.put((high shl 4 or low).toByte())
                    i += 3
                } else {
                    output.put(if (input[i] == '+'.code.toByte()) ' '.code.toByte() else input[i])
                    i++
                }
            }
            output.flip()
            return try {
                // newDecoder 遇到不合法的字节会抛异常，String(bytes) 会悄悄换成 U+FFFD
                Charsets.UTF_8.newDecoder().decode(output).toString()
            } catch (e: CharacterCodingException) {
                null
            }
        }

        private fun hexValue(byte: Byte?): Int = when (val c = byte?.toInt()?.toChar()) {
            in '0'..'9' -> c!! - '0'
            in 'a'..'f' -> c!! - 'a' + 10
            in 'A'..'F' -> c!! - 'A' + 10
            else -> -1
        }

        private fun integer(text: String): Long? = text.trim(::isSpace).toLongOrNull()

        /**
         * 去掉空白和连字符后按 Base32 解码。有别的字符、`=` 不在结尾、长度不对（会丢字符）
         * 或者解出来是空的，都返回 null。
         */
        private fun decodeSecret(secret: String): ByteArray? {
            val chars = secret.uppercase(Locale.ROOT).filterNot { it == '-' || isSpace(it) }
                .trimEnd('=')
            if (chars.isEmpty() || chars.length % 8 in setOf(1, 3, 6)) return null

            val key = ByteArray(chars.length * 5 / 8)
            var buffer = 0
            var bits = 0
            var written = 0
            for (c in chars) {
                val value = when (c) {
                    in 'A'..'Z' -> c - 'A'
                    in '2'..'7' -> c - '2' + 26
                    else -> return null
                }
                buffer = (buffer shl 5 or value) and 0xfff
                bits += 5
                if (bits >= 8) {
                    bits -= 8
                    key[written++] = (buffer shr bits).toByte()
                }
            }
            return key
        }
    }
}
