package com.asen.password.autofill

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
    /** 选中的输入框所在网页的域名（浏览器 / WebView 场景，原生界面为 null） */
    val webDomain: String?,
    /** 用户名/邮箱字段的 AutofillId */
    val usernameId: AutofillId?,
    /** 密码字段的 AutofillId */
    val passwordId: AutofillId?,
    /** 验证码字段的 AutofillId。只在用户点的就是验证码框时有值，这时前两个都是 null */
    val oneTimeCodeId: AutofillId? = null,
)

/**
 * 从 AssistStructure 中识别用户名、密码和验证码输入框。
 *
 * 先把所有可见的输入框按出现顺序收集起来（记下所属网页的域名），再挑：
 * 1. 密码框：用户点的框本身能当登录密码时就用它；否则优先明确标了密码 / 当前密码的；
 *    再没有才用网页 type="password" 或掩码 inputType 的框，但排在新密码框（注册、改密码）
 *    之后的不这样猜
 * 2. 用户名框：和密码框同一网页里明确标了用户名的；没有就用密码框前面最近的普通文本框
 * 3. 域名取选中的密码框（没有密码框时取用户名框）所在的网页，查条目和填充对的是同一个网站
 *
 * 一个界面里有多个网页时，只看用户正在操作的那个（按网页文档区分，同一网站开在两个
 * WebView 里也分得开）。同一网页里的多个表单目前不区分
 * （AssistStructure 没有可靠的表单边界；Chrome 一般只交出当前表单）。
 *
 * 标成新密码（new-password）的框一律不用，看不见的框也不用。
 *
 * 标成一次性验证码（one-time-code / smsOTPCode）的框不会当成用户名或密码；用户点的就是它时
 * 改填验证码。只认明确标注的，不按名称猜；拆成一格一个数字的填不了，跳过。
 */
@RequiresApi(Build.VERSION_CODES.O)
class StructureParser(
    private val structure: AssistStructure,
    /** 系统给的当前聚焦输入框（Android 10 起有），拿不到时传 null，退回看节点的聚焦状态 */
    private val focusedId: AutofillId? = null,
) {

    private enum class Role {
        /** 明确标成密码 / 当前密码 */
        EXPLICIT_PASSWORD,

        /** 只靠输入类型（掩码、type="password"）认出来的密码框 */
        FALLBACK_PASSWORD,

        /** 明确标成登录用户名 */
        USERNAME,

        /** 普通文本框，可能是用户名 */
        TEXT,
    }

    /**
     * 输入框所属的文档：每遇到一个带域名的节点（一个网页）就开一个新的，原生界面是 0 号。
     * 按文档而不是域名区分，同一网站开在两个 WebView 里也不会混在一起
     */
    private data class Scope(val id: Int, val domain: String?)

    private data class Field(
        val id: AutofillId,
        val role: Role,
        val scope: Scope,
        val order: Int,
    )

    private val fields = mutableListOf<Field>()

    /** 能填完整验证码的验证码框，按出现顺序 */
    private val oneTimeCodeFields = mutableListOf<Pair<AutofillId, Scope>>()
    private var nextScopeId = 1

    /** 每个文档里第一个新密码框出现时的位置（文档 id → 当时已收集的字段数） */
    private val firstNewPasswordOrder = mutableMapOf<Int, Int>()

    /** 用户正在操作的输入框所在文档；没找到时为 null，不限定 */
    private var focusedScope: Int? = null

    /** 用户正在操作的输入框；系统没给时取输入框自己的聚焦状态 */
    private var focusedFieldId: AutofillId? = focusedId

    fun parse(): ParsedStructure {
        val windowNode = structure.getWindowNodeAt(0)
        // 窗口标题是界面自己定的，不能当包名用；包名取系统给的 Activity 组件
        val packageName = structure.activityComponent?.packageName
            ?: windowNode.title.toString().substringBefore("/")

        traverseNode(windowNode.rootViewNode, Scope(0, null), parentVisible = true)

        oneTimeCodeFields.firstOrNull { it.first == focusedFieldId }?.let { (id, scope) ->
            return ParsedStructure(
                packageName = packageName,
                webDomain = scope.domain,
                usernameId = null,
                passwordId = null,
                oneTimeCodeId = id,
            )
        }

        // 一个界面里有多个网页时，只在用户正在操作的那个网页里挑，
        // 不然可能挑中别的网页的框，用户点的地方反而没有建议
        val candidates = focusedScope?.let { s -> fields.filter { it.scope.id == s } } ?: fields

        // 用户点的就是一个能用的密码框时直接用它，否则下拉建议不会出现在用户点的框上
        val password = candidates.firstOrNull { it.id == focusedFieldId && isLoginPassword(it) }
            ?: candidates.firstOrNull { it.role == Role.EXPLICIT_PASSWORD }
            ?: candidates.firstOrNull { it.role == Role.FALLBACK_PASSWORD && isLoginPassword(it) }

        val username = if (password != null) {
            candidates.firstOrNull { it.role == Role.USERNAME && it.scope == password.scope }
                ?: candidates.lastOrNull {
                    it.role == Role.TEXT && it.scope == password.scope && it.order < password.order
                }
        } else {
            candidates.firstOrNull { it.role == Role.USERNAME }
        }

        return ParsedStructure(
            packageName = packageName,
            webDomain = (password ?: username)?.scope?.domain,
            usernameId = username?.id,
            passwordId = password?.id,
        )
    }

    /**
     * 能不能当登录密码填。没标注的掩码框出现在新密码框之后时不算：注册、改密码页上
     * 没标注的“确认密码”框也是 type="password"。在新密码框之前的（改密码页的旧密码）照常算
     */
    private fun isLoginPassword(field: Field): Boolean = when (field.role) {
        Role.EXPLICIT_PASSWORD -> true
        Role.FALLBACK_PASSWORD -> firstNewPasswordOrder[field.scope.id]
            ?.let { field.order < it } ?: true
        else -> false
    }

    private fun traverseNode(
        node: AssistStructure.ViewNode,
        inheritedScope: Scope,
        parentVisible: Boolean,
    ) {
        // 网页里的节点归属最近一层带域名的节点（一个界面里可能有多个 WebView）。
        // 有的浏览器会在同一网页的每个节点上重复带域名，和外层一样的不算新网页
        val scope = node.webDomain?.takeIf { it.isNotBlank() && it != inheritedScope.domain }
            ?.let { Scope(nextScopeId++, it) }
            ?: inheritedScope
        val visible = parentVisible && node.visibility == View.VISIBLE

        if (focusedId != null && node.autofillId == focusedId) focusedScope = scope.id
        // 禁用的框填进去也用不了
        if (visible && node.isEnabled) classify(node, scope)

        for (i in 0 until node.childCount) {
            traverseNode(node.getChildAt(i), scope, visible)
        }
    }

    private fun classify(node: AssistStructure.ViewNode, scope: Scope) {
        val id = node.autofillId ?: return
        val inputType = node.inputType
        val className = node.className ?: ""
        // 浏览器（Chrome 的虚拟视图结构）里输入框的类型只放在 HTML 属性里，
        // inputType 和 autofillHints 不一定有，不看的话认不出网页的密码框
        val htmlInput = node.htmlInfo?.tag.equals("input", ignoreCase = true)
        val htmlType = htmlAttribute(node, "type")?.lowercase()
        // autofillHints（Chrome 会把网页的 autocomplete 也放进来）和 HTML autocomplete 都可能
        // 一项里有多个值（如 "section-login username webauthn"），按任意空白拆开后逐个比较。
        // 统一成小写、去掉连字符和下划线：current-password / currentPassword 视为同一个
        val keys = (node.autofillHints.orEmpty().asSequence() + htmlAttribute(node, "autocomplete"))
            .filterNotNull()
            .flatMap { it.split(whitespace).asSequence() }
            .filter { it.isNotEmpty() }
            .map { normalizeHint(it) }
            .toSet()

        val isEditText = className.contains("EditText", ignoreCase = true) ||
            (htmlInput && (htmlType == null || htmlType in htmlTextTypes))

        val inputTypePassword =
            (inputType and InputType.TYPE_MASK_VARIATION) in listOf(
                InputType.TYPE_TEXT_VARIATION_PASSWORD,
                InputType.TYPE_TEXT_VARIATION_VISIBLE_PASSWORD,
                InputType.TYPE_TEXT_VARIATION_WEB_PASSWORD,
            )
        val masked = htmlType == "password" || inputTypePassword

        // 拿不到系统给的聚焦框时，只认输入框自己的聚焦状态：外层 WebView 也可能标成聚焦，
        // 但它不是网页里的那一层，用它划范围会把网页里的框全排除掉
        if (focusedId == null && focusedScope == null && node.isFocused &&
            (isEditText || htmlInput || masked || keys.isNotEmpty())
        ) {
            focusedScope = scope.id
            focusedFieldId = id
        }

        // 新密码框（改密码、注册）和验证码框（有时也是掩码输入）都不能填已保存的密码，
        // 也不能当用户名
        if ("newpassword" in keys) {
            firstNewPasswordOrder.putIfAbsent(scope.id, fields.size)
            return
        }
        if (keys.any { it in otpKeys }) {
            val maxLength = htmlAttribute(node, "maxlength")?.toIntOrNull() ?: node.maxTextLength
            if ((isEditText || htmlInput || masked) && maxLength != 1) {
                oneTimeCodeFields += id to scope
            }
            return
        }

        val role = when {
            "password" in keys || "currentpassword" in keys -> Role.EXPLICIT_PASSWORD
            // 明确的用户名标注优先于按输入类型猜：有的 App 给用户名框用可见密码键盘
            // （TYPE_TEXT_VARIATION_VISIBLE_PASSWORD）来关掉联想。
            // 只认明确标成登录用户名的框。网页里 type="email" 或 autocomplete="email" 的框
            // 也可能是订阅、结账的联系邮箱，只当普通文本框，有密码框时才可能用上
            keys.any { it in usernameHintKeys } -> Role.USERNAME
            masked -> Role.FALLBACK_PASSWORD
            isEditText -> Role.TEXT
            else -> return
        }
        fields += Field(id, role, scope, fields.size)
    }

    private fun htmlAttribute(node: AssistStructure.ViewNode, name: String): String? =
        node.htmlInfo?.attributes
            ?.firstOrNull { it.first.equals(name, ignoreCase = true) }
            ?.second

    private companion object {
        /** 可以当用户名候选的 HTML 输入框类型 */
        val htmlTextTypes = setOf("text", "email", "tel")

        /** 原生 App 的 autofillHints 里表示登录账号的值（已经过 [normalizeHint]） */
        val usernameHintKeys = setOf(
            normalizeHint(View.AUTOFILL_HINT_USERNAME),
            normalizeHint(View.AUTOFILL_HINT_EMAIL_ADDRESS),
            normalizeHint(View.AUTOFILL_HINT_PHONE),
        )

        /** 一次性验证码框（已经过 [normalizeHint]） */
        val otpKeys = setOf("onetimecode", "smsotpcode")

        val whitespace = Regex("\\s+")

        fun normalizeHint(hint: String): String =
            hint.lowercase().replace("-", "").replace("_", "")
    }
}
