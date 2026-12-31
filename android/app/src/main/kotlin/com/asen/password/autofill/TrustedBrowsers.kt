package com.asen.password.autofill

import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.util.Log
import java.security.MessageDigest

private const val TAG = "PV_TrustedBrowsers"

/**
 * 受信浏览器白名单：包名加签名证书的 SHA-256 摘要。
 *
 * 自动填充请求里的 webDomain 是请求方 App 自己填的，任何 App 都能声称自己在显示某个网站。
 * 只有这里列出、而且签名对得上的浏览器，才按 webDomain 匹配网站条目；其余 App 的网页不给建议，
 * 自己的界面按 `androidapp://包名` 匹配（见 [UrlMatcher]）。
 *
 * 摘要取自 Google 密码管理器的特权应用列表（Bitwarden Android 仓库
 * app/src/main/assets/fido2_privileged_google.json 收录的同一份），只收 release 签名。
 * 一个包有多个摘要时表示几把可接受的证书（换过签名或不同渠道），对上任意一把即可。
 *
 * 要看到这些包的签名，AndroidManifest.xml 的 <queries> 里必须列出同样的包名。
 */
internal object TrustedBrowsers {

    private val fingerprints: Map<String, Set<String>> = mapOf(
        "com.android.chrome" to setOf(
            "F0:FD:6C:5B:41:0F:25:CB:25:C3:B5:33:46:C8:97:2F:AE:30:F8:EE:74:11:DF:91:04:80:AD:6B:2D:60:DB:83",
        ),
        "com.chrome.beta" to setOf(
            "DA:63:3D:34:B6:9E:63:AE:21:03:B4:9D:53:CE:05:2F:C5:F7:F3:C5:3A:AB:94:FD:C2:A2:08:BD:FD:14:24:9C",
            "3D:7A:12:23:01:9A:A3:9D:9E:A0:E3:43:6A:B7:C0:89:6B:FB:4F:B6:79:F4:DE:5F:E7:C2:3F:32:6C:8F:99:4A",
        ),
        "com.chrome.dev" to setOf(
            "90:44:EE:5F:EE:4B:BC:5E:21:DD:44:66:54:31:C4:EB:1F:1F:71:A3:27:16:A0:BC:92:7B:CB:B3:92:33:CA:BF",
            "3D:7A:12:23:01:9A:A3:9D:9E:A0:E3:43:6A:B7:C0:89:6B:FB:4F:B6:79:F4:DE:5F:E7:C2:3F:32:6C:8F:99:4A",
        ),
        "com.chrome.canary" to setOf(
            "20:19:DF:A1:FB:23:EF:BF:70:C5:BC:D1:44:3C:5B:EA:B0:4F:3F:2F:F4:36:6E:9A:C1:E3:45:76:39:A2:4C:FC",
        ),
        "org.mozilla.firefox" to setOf(
            "A7:8B:62:A5:16:5B:44:94:B2:FE:AD:9E:76:A2:80:D2:2D:93:7F:EE:62:51:AE:CE:59:94:46:B2:EA:31:9B:04",
        ),
        "org.mozilla.firefox_beta" to setOf(
            "A7:8B:62:A5:16:5B:44:94:B2:FE:AD:9E:76:A2:80:D2:2D:93:7F:EE:62:51:AE:CE:59:94:46:B2:EA:31:9B:04",
        ),
        "org.mozilla.fenix" to setOf(
            "50:04:77:90:88:E7:F9:88:D5:BC:5C:C5:F8:79:8F:EB:F4:F8:CD:08:4A:1B:2A:46:EF:D4:C8:EE:4A:EA:F2:11",
        ),
        "org.mozilla.focus" to setOf(
            "62:03:A4:73:BE:36:D6:4E:E3:7F:87:FA:50:0E:DB:C7:9E:AB:93:06:10:AB:9B:9F:A4:CA:7D:5C:1F:1B:4F:FC",
        ),
        "org.mozilla.klar" to setOf(
            "62:03:A4:73:BE:36:D6:4E:E3:7F:87:FA:50:0E:DB:C7:9E:AB:93:06:10:AB:9B:9F:A4:CA:7D:5C:1F:1B:4F:FC",
        ),
        "com.microsoft.emmx" to setOf(
            "01:E1:99:97:10:A8:2C:27:49:B4:D5:0C:44:5D:C8:5D:67:0B:61:36:08:9D:0A:76:6A:73:82:7C:82:A1:EA:C9",
        ),
        "com.microsoft.emmx.beta" to setOf(
            "01:E1:99:97:10:A8:2C:27:49:B4:D5:0C:44:5D:C8:5D:67:0B:61:36:08:9D:0A:76:6A:73:82:7C:82:A1:EA:C9",
        ),
        "com.microsoft.emmx.dev" to setOf(
            "01:E1:99:97:10:A8:2C:27:49:B4:D5:0C:44:5D:C8:5D:67:0B:61:36:08:9D:0A:76:6A:73:82:7C:82:A1:EA:C9",
        ),
        "com.microsoft.emmx.canary" to setOf(
            "01:E1:99:97:10:A8:2C:27:49:B4:D5:0C:44:5D:C8:5D:67:0B:61:36:08:9D:0A:76:6A:73:82:7C:82:A1:EA:C9",
        ),
        "com.sec.android.app.sbrowser" to setOf(
            "34:DF:0E:7A:9F:1C:F1:89:2E:45:C0:56:B4:97:3C:D8:1C:CF:14:8A:40:50:D1:1A:EA:4A:C5:A6:5F:90:0A:42",
        ),
        "com.sec.android.app.sbrowser.beta" to setOf(
            "34:DF:0E:7A:9F:1C:F1:89:2E:45:C0:56:B4:97:3C:D8:1C:CF:14:8A:40:50:D1:1A:EA:4A:C5:A6:5F:90:0A:42",
        ),
        "com.brave.browser" to setOf(
            "9C:2D:B7:05:13:51:5F:DB:FB:BC:58:5B:3E:DF:3D:71:23:D4:DC:67:C9:4F:FD:30:63:61:C1:D7:9B:BF:18:AC",
        ),
        "com.brave.browser_beta" to setOf(
            "9C:2D:B7:05:13:51:5F:DB:FB:BC:58:5B:3E:DF:3D:71:23:D4:DC:67:C9:4F:FD:30:63:61:C1:D7:9B:BF:18:AC",
        ),
        "com.brave.browser_nightly" to setOf(
            "9C:2D:B7:05:13:51:5F:DB:FB:BC:58:5B:3E:DF:3D:71:23:D4:DC:67:C9:4F:FD:30:63:61:C1:D7:9B:BF:18:AC",
        ),
        "com.vivaldi.browser" to setOf(
            "E8:A7:85:44:65:5B:A8:C0:98:17:F7:32:76:8F:56:89:B1:66:2E:C4:B2:BC:5A:0B:C0:EC:13:8D:33:CA:3D:1E",
        ),
        "com.opera.browser" to setOf(
            "5D:6A:FB:F8:7F:65:2A:F0:46:47:AD:A0:DF:63:4C:F2:23:70:90:0B:16:4B:09:D5:0B:D2:3A:A2:CB:52:85:B8",
        ),
        "com.opera.browser.beta" to setOf(
            "5D:6A:FB:F8:7F:65:2A:F0:46:47:AD:A0:DF:63:4C:F2:23:70:90:0B:16:4B:09:D5:0B:D2:3A:A2:CB:52:85:B8",
        ),
        "com.duckduckgo.mobile.android" to setOf(
            "BB:7B:B3:1C:57:3C:46:A1:DA:7F:C5:C5:28:A6:AC:F4:32:10:84:56:FE:EC:50:81:0C:7F:33:69:4E:B3:D2:D4",
        ),
    )

    /** 白名单里的包名，供测试和清单核对 */
    val packageNames: Set<String> get() = fingerprints.keys

    /** [packageName] 在白名单里，且安装包的签名证书和登记的摘要对得上。 */
    fun isTrusted(context: Context, packageName: String?): Boolean {
        if (packageName.isNullOrBlank()) return false
        val allowed = fingerprints[packageName] ?: return false
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                // 按摘要直接问系统，换过签名（证书轮换）的历史证书也算
                val pm = context.packageManager
                allowed.any { fp ->
                    pm.hasSigningCertificate(
                        packageName,
                        fingerprintBytes(fp),
                        PackageManager.CERT_INPUT_SHA256,
                    )
                }
            } else {
                legacySignaturesMatch(context, packageName, allowed)
            }
        } catch (e: Exception) {
            Log.w(TAG, "Signature check failed: ${e.javaClass.simpleName}")
            false
        }
    }

    /** Android 8.x：没有 hasSigningCertificate，自己算每个签名的摘要，必须全部在登记里 */
    @Suppress("DEPRECATION")
    private fun legacySignaturesMatch(
        context: Context,
        packageName: String,
        allowed: Set<String>,
    ): Boolean {
        val info = context.packageManager.getPackageInfo(
            packageName,
            PackageManager.GET_SIGNATURES,
        )
        val signatures = info.signatures ?: return false
        if (signatures.isEmpty()) return false
        val allowedBytes = allowed.map(::fingerprintBytes)
        return signatures.all { sig ->
            val digest = MessageDigest.getInstance("SHA-256").digest(sig.toByteArray())
            allowedBytes.any { it.contentEquals(digest) }
        }
    }

    private fun fingerprintBytes(fingerprint: String): ByteArray =
        fingerprint.split(':').map { it.toInt(16).toByte() }.toByteArray()
}
