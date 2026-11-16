package com.sen.password_vault.autofill

import android.app.assist.AssistStructure
import android.os.Build
import android.text.InputType
import android.view.View
import android.view.autofill.AutofillId
import androidx.annotation.RequiresApi

/** 解析后的表单结构 */
data class ParsedStructure(
    /** 宿主 App 包名 */
    val packageName: String,
    /** Web 域名（浏览器场景，可能为 null） */
    val webDomain: String?,
    /** 用户名/邮箱字段的 AutofillId */
    val usernameId: AutofillId?,
    /** 密码字段的 AutofillId */
    val passwordId: AutofillId?,
)

/**
 * 从 AssistStructure 中识别用户名和密码输入框。
 *
 * 识别策略（优先级由高到低）：
 * 1. autofillHints 包含 AUTOFILL_HINT_USERNAME / EMAIL_ADDRESS / PASSWORD
 * 2. inputType 包含 TYPE_TEXT_VARIATION_PASSWORD 系列
 * 3. 启发式：密码字段之前的普通文本 EditText 视为用户名
 */
@RequiresApi(Build.VERSION_CODES.O)
class StructureParser(private val structure: AssistStructure) {

    private var usernameId: AutofillId? = null
    private var passwordId: AutofillId? = null
    private var webDomain: String? = null

    // 在找到密码字段之前遇到的最后一个普通文本 EditText（用于启发式识别）
    private var lastTextEditId: AutofillId? = null

    fun parse(): ParsedStructure {
        val windowNode = structure.getWindowNodeAt(0)
        // 窗口标题是界面自己定的，不能当包名用；包名取系统给的 Activity 组件
        val packageName = structure.activityComponent?.packageName
            ?: windowNode.title.toString().substringBefore("/")

        traverseNode(windowNode.rootViewNode)

        // 启发式兜底：若识别到密码但未找到用户名，把密码前的最后一个文本框当用户名
        if (passwordId != null && usernameId == null) {
            usernameId = lastTextEditId
        }

        return ParsedStructure(
            packageName = packageName,
            webDomain = webDomain,
            usernameId = usernameId,
            passwordId = passwordId,
        )
    }

    private fun traverseNode(node: AssistStructure.ViewNode) {
        // 提取 Web 域名（取第一个非空值）
        if (webDomain == null) {
            webDomain = node.webDomain?.takeIf { it.isNotBlank() }
        }

        val hints = node.autofillHints
        val inputType = node.inputType
        val className = node.className ?: ""
        val isEditText = className.contains("EditText", ignoreCase = true)

        val hintPassword = hints?.any { h ->
            h.equals(View.AUTOFILL_HINT_PASSWORD, ignoreCase = true) ||
                h.equals("currentPassword", ignoreCase = true) ||
                h.equals("newPassword", ignoreCase = true)
        } ?: false

        val hintUsername = hints?.any { h ->
            h.equals(View.AUTOFILL_HINT_USERNAME, ignoreCase = true) ||
                h.equals(View.AUTOFILL_HINT_EMAIL_ADDRESS, ignoreCase = true) ||
                h.equals(View.AUTOFILL_HINT_PHONE, ignoreCase = true)
        } ?: false

        val inputTypePassword =
            (inputType and InputType.TYPE_MASK_VARIATION) in listOf(
                InputType.TYPE_TEXT_VARIATION_PASSWORD,
                InputType.TYPE_TEXT_VARIATION_VISIBLE_PASSWORD,
                InputType.TYPE_TEXT_VARIATION_WEB_PASSWORD,
            )

        when {
            (hintPassword || inputTypePassword) && passwordId == null -> {
                passwordId = node.autofillId
            }
            hintUsername && usernameId == null -> {
                usernameId = node.autofillId
            }
            isEditText && !inputTypePassword -> {
                // 记录为候选用户名（启发式兜底）
                if (passwordId == null) lastTextEditId = node.autofillId
            }
        }

        for (i in 0 until node.childCount) {
            traverseNode(node.getChildAt(i))
        }
    }
}
