package com.asen.password.autofill

import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import java.io.File

class UrlMatcherTest {
    private val app = "com.example.chat"

    /** 样例和 Dart、Swift 共用 */
    @Test
    fun hostVectorsMatchDart() {
        // 单元测试的工作目录是 android/app
        val hosts = JSONObject(File("../../test/fixtures/autofill/host_vectors.json").readText())
            .getJSONArray("hosts")
        assertTrue(hosts.length() > 0)
        for (i in 0 until hosts.length()) {
            val vector = hosts.getJSONObject(i)
            val url = vector.getString("url")
            assertEquals(url, vector.opt("host") as? String, UrlMatcher.hostOf(url))
        }
    }

    @Test
    fun webPageMatchesByDomainOnly() {
        assertTrue(UrlMatcher.matches(listOf("example.com"), app, "login.example.com"))
        assertFalse(UrlMatcher.matches(listOf("login.example.com"), app, "example.com"))
        // 网页里不给只按包名对得上的账号，域名没法比的网页也一样
        assertFalse(UrlMatcher.matches(listOf("androidapp://$app"), app, "example.com"))
        assertFalse(UrlMatcher.matches(listOf("androidapp://$app"), app, "localhost"))
    }

    @Test
    fun appScreenMatchesByPackageOnly() {
        assertTrue(UrlMatcher.matches(listOf("AndroidApp://$app/"), app, null))
        assertFalse(UrlMatcher.matches(listOf("example.com"), app, null))
    }
}
