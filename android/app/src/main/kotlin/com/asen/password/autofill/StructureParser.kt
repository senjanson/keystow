package com.asen.password.autofill

import android.app.assist.AssistStructure
import android.os.Build
import android.text.InputType
import android.view.View
import android.view.autofill.AutofillId
import androidx.annotation.RequiresApi

/** 解析后的表单结构。[Id] 在系统里是 [AutofillId] */
data class ParsedStructure<Id>(
    /** 选中的输入框所在网页的域名（浏览器 / WebView 场景，原生界面为 null） */
    val webDomain: String?,
    /** 用户名/邮箱字段的 AutofillId */
    val usernameId: Id?,
    /** 密码字段的 AutofillId */
    val passwordId: Id?,
    /** 验证码字段的 AutofillId。只在用户点的就是验证码框时有值，这时前两个都是 null */
    val oneTimeCodeId: Id? = null,
)

/** 界面里的一个节点，只有识别输入框要看的内容。单元测试里造不出系统的 ViewNode，所以隔一层 */
interface FormNode<Id> {
    val id: Id?
    val webDomain: String?
    val visible: Boolean
    val enabled: Boolean
    val focused: Boolean
    val inputType: Int

    /** 系统按文字填充它（[View.AUTOFILL_TYPE_TEXT]） */
    val fillsText: Boolean
    val className: String
    val hints: List<String>

    /** 网页元素的标签名，不是网页时为 null */
    val htmlTag: String?
    val htmlAttributes: List<Pair<String, String>>

    /** 最多能输几个字，没有限制时是 -1 */
    val maxTextLength: Int
    val children: Sequence<FormNode<Id>>
}

@RequiresApi(Build.VERSION_CODES.O)
private class ViewFormNode(private val node: AssistStructure.ViewNode) : FormNode<AutofillId> {
    override val id get() = node.autofillId
    override val webDomain get() = node.webDomain
    override val visible get() = node.visibility == View.VISIBLE
    override val enabled get() = node.isEnabled
    override val focused get() = node.isFocused
    override val inputType get() = node.inputType
    override val fillsText get() = node.autofillType == View.AUTOFILL_TYPE_TEXT
    override val className get() = node.className ?: ""
    override val hints get() = node.autofillHints.orEmpty().filterNotNull()
    override val htmlTag get() = node.htmlInfo?.tag
    override val htmlAttributes
        get() = node.htmlInfo?.attributes.orEmpty().map { (it.first ?: "") to (it.second ?: "") }
    override val maxTextLength get() = node.maxTextLength
    override val children
        get() = (0 until node.childCount).asSequence().map { ViewFormNode(node.getChildAt(it)) }
}

/** 请求方 App 的包名 */
@RequiresApi(Build.VERSION_CODES.O)
fun AssistStructure.requesterPackage(): String =
    // 窗口标题是界面自己定的，不能当包名用；包名取系统给的 Activity 组件
    activityComponent?.packageName ?: getWindowNodeAt(0).title.toString().substringBefore("/")

/** 所有窗口的最上层节点：先是界面本身，后面是它弹出来的对话框 */
@RequiresApi(Build.VERSION_CODES.O)
fun AssistStructure.windowRoots(): List<FormNode<AutofillId>> =
    (0 until windowNodeCount).map { ViewFormNode(getWindowNodeAt(it).rootViewNode) }

/**
 * 识别用户名、密码和验证码输入框。
 *
 * 先把所有可见的输入框按出现顺序收集起来（记下所属网页的域名），再挑：
 * 1. 密码框：用户点的框本身能当登录密码时就用它；否则优先明确标了密码 / 当前密码的；
 *    再没有才用网页 type="password" 或掩码 inputType 的框，但排在新密码框（注册、改密码）
 *    之后的不这样猜。“可见密码”类型的框只在没有别的密码框时才算密码框
 * 2. 用户名框：和密码框同一网页里明确标了用户名的；没有就用密码框前面最近的普通文本框
 * 3. 域名取选中的密码框（没有密码框时取用户名框）所在的网页，查条目和填充对的是同一个网站
 *
 * 一个界面里有多个窗口（弹出来的登录对话框）、多个网页时，只看用户正在操作的那个（按网页
 * 文档区分，同一网站开在两个 WebView 里也分得开）。不知道是哪个时，也不把两处的框配成一对。同一网页里的多个表单目前不区分
 * （AssistStructure 没有可靠的表单边界；Chrome 一般只交出当前表单）。
 *
 * 标成新密码（new-password）、新账号（new-username）的框一律不用，看不见的框也不用。
 *
 * 标成一次性验证码（one-time-code / smsOTPCode）的框不会当成用户名或密码；用户点的就是它时
 * 改填验证码。只认明确标注的，不按名称猜；拆成一格一个数字的填不了，跳过。
 */
class StructureParser<Id : Any>(
    /** 各个窗口的最上层节点，弹出来的排在后面 */
    private val windows: List<FormNode<Id>>,
    /** 系统给的当前聚焦输入框（Android 10 起有），拿不到时传 null，退回看节点的聚焦状态 */
    private val focusedId: Id? = null,
) {

    private enum class Role {
        /** 明确标成密码 / 当前密码 */
        EXPLICIT_PASSWORD,

        /** 只靠输入类型（掩码、type="password"）认出来的密码框 */
        FALLBACK_PASSWORD,

        /**
         * “可见密码”类型。可能是点了“显示密码”的密码框，也可能是借它关掉联想的账号框：
         * 有别的密码框时当普通文本框，没有时才当密码框，分不清时都不算（[isUnclear]）
         */
        VISIBLE_PASSWORD,

        /** 明确标成登录用户名 */
        USERNAME,

        /** 普通文本框，可能是用户名 */
        TEXT,
    }

    /**
     * 输入框所属的文档：每个窗口的原生界面一个，每遇到一个带域名的节点（一个网页）再开一个。
     * 按文档而不是域名区分，同一网站开在两个 WebView 里也不会混在一起
     */
    private data class Scope(val id: Int, val domain: String?)

    private data class Field<Id>(
        val id: Id,
        val role: Role,
        val scope: Scope,
        val order: Int,
    )

    private val fields = mutableListOf<Field<Id>>()

    /** 能填完整验证码的验证码框，按出现顺序 */
    private val oneTimeCodeFields = mutableListOf<Pair<Id, Scope>>()
    private var nextScopeId = 0

    /** 每个文档里第一个新密码框出现时的位置（文档 id → 当时已收集的字段数） */
    private val firstNewPasswordOrder = mutableMapOf<Int, Int>()

    /** 用户正在操作的输入框所在文档；没找到时为 null，不限定 */
    private var focusedScope: Int? = null

    /** 用户正在操作的输入框；系统没给时取输入框自己的聚焦状态 */
    private var focusedFieldId: Id? = focusedId

    fun parse(): ParsedStructure<Id> {
        // 从最上面的窗口看起：不知道焦点在哪时先用对话框里的。底下的界面还会留着自己的
        // 聚焦状态，不能先看它
        for (root in windows.asReversed()) {
            traverseNode(root, Scope(nextScopeId++, null), parentVisible = true)
        }

        oneTimeCodeFields.firstOrNull { it.first == focusedFieldId }?.let { (id, scope) ->
            return ParsedStructure(
                webDomain = scope.domain,
                usernameId = null,
                passwordId = null,
                oneTimeCodeId = id,
            )
        }

        // 一个界面里有多个网页时，只在用户正在操作的那个网页里挑，
        // 不然可能挑中别的网页的框，用户点的地方反而没有建议
        val candidates = focusedScope?.let { s -> fields.filter { it.scope.id == s } } ?: fields

        // 用户点的框分不清是账号还是旧密码，哪种都可能填错
        if (candidates.any { it.id == focusedFieldId && isUnclear(it) }) {
            return ParsedStructure(webDomain = null, usernameId = null, passwordId = null)
        }

        // 用户点的就是一个能用的密码框时直接用它，否则下拉建议不会出现在用户点的框上
        val password = candidates.firstOrNull { it.id == focusedFieldId && isLoginPassword(it) }
            ?: candidates.firstOrNull { it.role == Role.EXPLICIT_PASSWORD }
            ?: candidates.firstOrNull { it.role == Role.FALLBACK_PASSWORD && isLoginPassword(it) }
            ?: candidates.firstOrNull { isLoginPassword(it) }

        val username = if (password != null) {
            candidates.firstOrNull { it.role == Role.USERNAME && it.scope == password.scope }
                ?: candidates.lastOrNull {
                    (it.role == Role.TEXT || it.role == Role.VISIBLE_PASSWORD && !isUnclear(it)) &&
                        it.scope == password.scope && it.order < password.order
                }
        } else {
            candidates.firstOrNull { it.role == Role.USERNAME }
        }

        return ParsedStructure(
            webDomain = (password ?: username)?.scope?.domain,
            usernameId = username?.id,
            passwordId = password?.id,
        )
    }

    /**
     * 能不能当登录密码填。没标注的掩码框出现在新密码框之后时不算：注册、改密码页上
     * 没标注的“确认密码”框也是 type="password"。在新密码框之前的（改密码页的旧密码）照常算
     */
    private fun isLoginPassword(field: Field<Id>): Boolean = when (field.role) {
        Role.EXPLICIT_PASSWORD -> true
        Role.FALLBACK_PASSWORD -> isBeforeNewPassword(field)
        Role.VISIBLE_PASSWORD -> isBeforeNewPassword(field) && fields.none {
            it.scope == field.scope &&
                (it.role == Role.EXPLICIT_PASSWORD || it.role == Role.FALLBACK_PASSWORD) &&
                isLoginPassword(it)
        }
        else -> false
    }

    /**
     * “可见密码”框加上两个以上没标注的密码框：可能是注册页的账号，也可能是改密码页上点了
     * “显示密码”的旧密码，光看类型分不出来
     */
    private fun isUnclear(field: Field<Id>): Boolean {
        if (field.role != Role.VISIBLE_PASSWORD) return false
        val others = fields.filter { it.scope == field.scope && isLoginPassword(it) }
        return others.none { it.role == Role.EXPLICIT_PASSWORD } &&
            others.count { it.role == Role.FALLBACK_PASSWORD } > 1
    }

    private fun isBeforeNewPassword(field: Field<Id>): Boolean =
        firstNewPasswordOrder[field.scope.id]?.let { field.order < it } ?: true

    private fun traverseNode(
        node: FormNode<Id>,
        inheritedScope: Scope,
        parentVisible: Boolean,
    ) {
        // 网页里的节点归属最近一层带域名的节点（一个界面里可能有多个 WebView）。
        // 有的浏览器会在同一网页的每个节点上重复带域名，和外层一样的不算新网页
        val scope = node.webDomain?.takeIf { it.isNotBlank() && it != inheritedScope.domain }
            ?.let { Scope(nextScopeId++, it) }
            ?: inheritedScope
        val visible = parentVisible && node.visible

        if (focusedId != null && node.id == focusedId) focusedScope = scope.id
        // 禁用的框填进去也用不了
        if (visible && node.enabled) classify(node, scope)

        for (child in node.children) traverseNode(child, scope, visible)
    }

    private fun classify(node: FormNode<Id>, scope: Scope) {
        val id = node.id ?: return
        val inputType = node.inputType
        val className = node.className
        // 浏览器（Chrome 的虚拟视图结构）里输入框的类型只放在 HTML 属性里，
        // inputType 和 autofillHints 不一定有，不看的话认不出网页的密码框
        val htmlInput = node.htmlTag.equals("input", ignoreCase = true)
        val htmlType = htmlAttribute(node, "type")?.lowercase()
        // autofillHints（Chrome 会把网页的 autocomplete 也放进来）和 HTML autocomplete 都可能
        // 一项里有多个值（如 "section-login username webauthn"），按任意空白拆开后逐个比较。
        // 统一成小写、去掉连字符和下划线：current-password / currentPassword 视为同一个
        val keys = (node.hints.asSequence() + htmlAttribute(node, "autocomplete"))
            .filterNotNull()
            .flatMap { it.split(whitespace).asSequence() }
            .filter { it.isNotEmpty() }
            .map { normalizeHint(it) }
            .toSet()

        val isEditText = className.contains("EditText", ignoreCase = true) ||
            (htmlInput && (htmlType == null || htmlType in htmlTextTypes))

        val variation = inputType and InputType.TYPE_MASK_VARIATION
        val visiblePassword = variation == InputType.TYPE_TEXT_VARIATION_VISIBLE_PASSWORD
        val masked = htmlType == "password" ||
            variation == InputType.TYPE_TEXT_VARIATION_PASSWORD ||
            variation == InputType.TYPE_TEXT_VARIATION_WEB_PASSWORD
        val isInput = isEditText || htmlInput || masked || visiblePassword

        // 拿不到系统给的聚焦框时，只认输入框自己的聚焦状态：外层 WebView 也可能标成聚焦，
        // 但它不是网页里的那一层，用它划范围会把网页里的框全排除掉
        if (focusedId == null && focusedScope == null && node.focused &&
            (isInput || keys.isNotEmpty())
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
        // 注册、改账号时的新账号框：填已保存的账号没有用
        if ("newusername" in keys) return
        if (keys.any { it in otpKeys }) {
            val maxLength = htmlAttribute(node, "maxlength")?.toIntOrNull() ?: node.maxTextLength
            // Flutter 做的界面不报控件类名，只说能按文字填充
            if ((isInput || node.fillsText) && maxLength != 1) {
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
            visiblePassword -> Role.VISIBLE_PASSWORD
            isEditText -> Role.TEXT
            else -> return
        }
        fields += Field(id, role, scope, fields.size)
    }

    private fun htmlAttribute(node: FormNode<Id>, name: String): String? =
        node.htmlAttributes
            .firstOrNull { it.first.equals(name, ignoreCase = true) }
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
