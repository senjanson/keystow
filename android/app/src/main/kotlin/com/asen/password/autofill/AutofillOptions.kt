package com.asen.password.autofill

import org.json.JSONObject
import java.io.File

/**
 * 主 App 写给自动填充的选项，`vault.db.autofill`，格式见 autofill_options_store.dart。
 * 文件不存在、读不了或内容不对时都按默认值（关闭）。
 */
internal data class AutofillOptions(
    /** 填密码时顺便把当前验证码复制到剪贴板 */
    val copyOneTimeCode: Boolean = false,
) {
    companion object {
        fun read(vaultDirectory: File): AutofillOptions = try {
            val json = JSONObject(File(vaultDirectory, "vault.db.autofill").readText())
            // 只认 JSON 的 true；optBoolean 会把字符串 "true" 也当成真
            AutofillOptions(copyOneTimeCode = json.opt("copyOneTimeCode") == true)
        } catch (e: Exception) {
            AutofillOptions()
        }
    }
}
