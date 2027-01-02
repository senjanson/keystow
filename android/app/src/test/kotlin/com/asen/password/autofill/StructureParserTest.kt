package com.asen.password.autofill

import android.text.InputType
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class StructureParserTest {
    private class Node(
        override val id: String?,
        override val inputType: Int = InputType.TYPE_CLASS_TEXT,
        override val className: String = "android.widget.EditText",
        override val hints: List<String> = emptyList(),
        override val webDomain: String? = null,
        override val focused: Boolean = false,
        override val fillsText: Boolean = true,
        override val maxTextLength: Int = -1,
        nodes: List<Node> = emptyList(),
    ) : FormNode<String> {
        override val visible = true
        override val enabled = true
        override val htmlTag: String? = null
        override val htmlAttributes = emptyList<Pair<String, String>>()
        override val children = nodes.asSequence()
    }

    private val masked = InputType.TYPE_CLASS_TEXT or InputType.TYPE_TEXT_VARIATION_PASSWORD
    private val shown = InputType.TYPE_CLASS_TEXT or InputType.TYPE_TEXT_VARIATION_VISIBLE_PASSWORD

    private fun window(vararg nodes: Node, domain: String? = null) = Node(
        null, className = "android.widget.FrameLayout", webDomain = domain, fillsText = false,
        nodes = nodes.toList(),
    )

    private fun parse(focused: String?, vararg windows: Node) =
        StructureParser(windows.toList(), focused).parse()

    // ── 可见密码类型的账号框（A70） ──

    @Test
    fun visiblePasswordFieldIsTheUsernameWhenThereIsARealPasswordField() {
        for (password in listOf(
            Node("pass", inputType = masked),
            Node("pass", hints = listOf("password")),
        )) {
            val page = window(Node("user", inputType = shown), password)
            for (focused in listOf("user", "pass", null)) {
                val form = parse(focused, page)
                assertEquals("user", form.usernameId)
                assertEquals("pass", form.passwordId)
            }
        }
    }

    /** 点了“显示密码”的密码框也是这个类型 */
    @Test
    fun visiblePasswordFieldIsThePasswordWhenItIsTheOnlyOne() {
        val page = window(Node("user"), Node("pass", inputType = shown))
        for (focused in listOf("user", "pass")) {
            val form = parse(focused, page)
            assertEquals("user", form.usernameId)
            assertEquals("pass", form.passwordId)
        }
    }

    /** 没有标注的注册页或改密码页：第一个框可能是账号，也可能是显示出来的旧密码 */
    @Test
    fun visiblePasswordFieldIsLeftAloneWhenItCouldBeEither() {
        val page = window(
            Node("first", inputType = shown),
            Node("second", inputType = masked),
            Node("third", inputType = masked),
        )
        val onFirst = parse("first", page)
        assertNull(onFirst.usernameId)
        assertNull(onFirst.passwordId)
        val onSecond = parse("second", page)
        assertNull("不能把账号填进可能是旧密码的框", onSecond.usernameId)
        assertEquals("second", onSecond.passwordId)
    }

    /** 改密码页：新密码框不算“别的密码框” */
    @Test
    fun visibleOldPasswordStillCountsBeforeNewPassword() {
        val form = parse(
            "old",
            window(
                Node("old", inputType = shown),
                Node("new", inputType = masked, hints = listOf("newPassword")),
                Node("again", inputType = masked),
            ),
        )
        assertEquals("old", form.passwordId)
    }

    /** 注册页的新账号框：不能填已保存的账号，也不能当成登录账号 */
    @Test
    fun newUsernameFieldIsNeverFilled() {
        for (hint in listOf("new-username", "newUsername")) {
            val form = parse(
                "user",
                window(
                    Node("user", hints = listOf(hint)),
                    Node("pass", inputType = masked),
                ),
            )
            assertNull(form.usernameId)
            assertEquals("pass", form.passwordId)
        }
        // 改账号的页面：旧账号照常填
        val form = parse(
            "old",
            window(
                Node("old", hints = listOf("username")),
                Node("new", hints = listOf("newUsername"), inputType = shown),
            ),
        )
        assertEquals("old", form.usernameId)
        assertNull(form.passwordId)
    }

    // ── 弹窗（A71） ──

    private val page = window(Node("pageUser"), Node("pagePass", inputType = masked))

    @Test
    fun readsTheDialogTheUserIsIn() {
        val dialog = window(Node("user"), Node("pass", inputType = masked))
        for (focused in listOf("user", "pass")) {
            val form = parse(focused, page, dialog)
            assertEquals("user", form.usernameId)
            assertEquals("pass", form.passwordId)
        }
        assertEquals("pagePass", parse("pageUser", page, dialog).passwordId)
    }

    /** 弹窗里只有账号框时，不能把底下页面的密码框也带上 */
    @Test
    fun neverPairsFieldsFromTwoWindows() {
        val dialog = window(Node("user", hints = listOf("username")))
        val form = parse("user", page, dialog)
        assertEquals("user", form.usernameId)
        assertNull(form.passwordId)

        // 不知道焦点在哪
        val onlyPassword = window(Node("pass", inputType = masked))
        val unknown = parse(null, window(Node("pageUser")), onlyPassword)
        assertEquals("pass", unknown.passwordId)
        assertNull(unknown.usernameId)
    }

    /** 系统没说焦点在哪时：底下的界面还留着自己的聚焦状态，以上面的窗口为准 */
    @Test
    fun topWindowWinsWhenBothClaimFocus() {
        val below = window(
            Node("pageUser", focused = true), Node("pagePass", inputType = masked),
        )
        val dialog = window(Node("user", focused = true), Node("pass", inputType = masked))
        assertEquals("pass", parse(null, below, dialog).passwordId)
    }

    @Test
    fun webPageInDialogKeepsItsOwnDomain() {
        val dialog = window(
            window(Node("user"), Node("pass", inputType = masked), domain = "b.example.com"),
        )
        val web = window(
            window(Node("x"), Node("y", inputType = masked), domain = "a.example.com"),
        )
        val form = parse("user", web, dialog)
        assertEquals("b.example.com", form.webDomain)
        assertEquals("pass", form.passwordId)
    }

    // ── Flutter 的验证码框（A73） ──

    @Test
    fun flutterCodeFieldHasNoClassName() {
        fun code(fillsText: Boolean, maxLength: Int = -1) = window(
            Node(
                "code", className = "", hints = listOf("smsOTPCode"),
                fillsText = fillsText, maxTextLength = maxLength,
            ),
        )
        assertEquals("code", parse("code", code(fillsText = true)).oneTimeCodeId)
        assertNull(parse("code", code(fillsText = false)).oneTimeCodeId)
        // 一格一个数字的填不了
        assertNull(parse("code", code(fillsText = true, maxLength = 1)).oneTimeCodeId)
    }

    // ── 填什么（A72） ──

    @Test
    fun blankUsernameLeavesTheUsernameFieldAlone() {
        fun values(username: String, passwordId: String? = "pass") =
            valuesToFill(Credential(username, "secret", null), "user", passwordId)
        assertEquals(listOf("user" to "me", "pass" to "secret"), values("me"))
        assertEquals(listOf("pass" to "secret"), values(""))
        assertEquals(emptyList<Pair<String, String>>(), values(" ", passwordId = null))
    }
}
