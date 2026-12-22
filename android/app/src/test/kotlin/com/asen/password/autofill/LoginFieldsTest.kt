package com.asen.password.autofill

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class LoginFieldsTest {
    @Test
    fun readsAllFields() {
        val login = LoginFields.parse(
            """{"username":"a","password":"p","totp":"GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ",
               "urls":["a.com"," ",null,3]}""",
        )
        assertEquals("a", login.username)
        assertEquals("p", login.password)
        assertEquals("287082", login.totp?.code(59_000))
        assertEquals(listOf("a.com"), login.urls)
    }

    /** 主 App 把没填的字段存成 null，不能读成字符串 "null" */
    @Test
    fun jsonNullMeansMissing() {
        for (json in listOf(
            """{"username":null,"password":null,"totp":null,"urls":null}""", "{}",
        )) {
            val login = LoginFields.parse(json)
            assertNull(login.username)
            assertEquals("", login.password)
            assertNull(login.totp)
            assertEquals(emptyList<String>(), login.urls)
        }
    }
}
