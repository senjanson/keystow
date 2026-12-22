package com.asen.password.autofill

import org.junit.Assert.assertEquals
import org.junit.Rule
import org.junit.Test
import org.junit.rules.TemporaryFolder
import java.io.File

class AutofillOptionsTest {
    @get:Rule
    val folder = TemporaryFolder()

    private fun copyWhenFileIs(content: String?): Boolean {
        val file = File(folder.root, "vault.db.autofill")
        if (content == null) file.delete() else file.writeText(content)
        return AutofillOptions.read(folder.root).copyOneTimeCode
    }

    @Test
    fun onlyExplicitTrueTurnsCopyOn() {
        assertEquals(true, copyWhenFileIs("""{"copyOneTimeCode":true}"""))
        for (off in listOf(
            null, "", "{", "[]", "{}", """{"copyOneTimeCode":false}""",
            """{"copyOneTimeCode":"true"}""", """{"copyOneTimeCode":1}""",
        )) {
            assertEquals("$off", false, copyWhenFileIs(off))
        }
    }
}
