package com.asen.password.autofill

import org.json.JSONArray
import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import java.io.File

/** 自动填充算出的验证码要和主 App 一模一样。向量由 test/core/crypto/totp_vectors_test.dart 生成。 */
class TotpTest {
    // 单元测试的工作目录是 android/app
    private val vectors =
        JSONObject(File("../../test/fixtures/autofill/totp_vectors.json").readText())

    @Test
    fun validVectorsMatchDart() {
        val valid = vectors.getJSONArray("valid").objects()
        assertTrue(valid.isNotEmpty())
        for (vector in valid) {
            val name = vector.getString("name")
            val config = TotpConfig.parse(vector.getString("raw"))
            assertNotNull("应该能解析：$name", config)
            assertEquals(name, vector.getString("algorithm"), config!!.algorithm.name)
            assertEquals(name, vector.getInt("digits"), config.digits)
            assertEquals(name, vector.getLong("period"), config.period)
            val codes = vector.getJSONArray("codes").objects()
            assertTrue(name, codes.isNotEmpty())
            for (expected in codes) {
                val timeMs = expected.getLong("timeMs")
                assertEquals("$name @ $timeMs", expected.getString("code"), config.code(timeMs))
                assertEquals(
                    "$name @ $timeMs", expected.getLong("secondsLeft"), config.secondsLeft(timeMs),
                )
            }
        }
    }

    @Test
    fun invalidVectorsGiveNoCode() {
        val invalid = vectors.getJSONArray("invalid").objects()
        assertTrue(invalid.isNotEmpty())
        for (vector in invalid) {
            assertNull(
                "不应该能解析：${vector.getString("name")}",
                TotpConfig.parse(vector.getString("raw")),
            )
        }
    }

    private fun JSONArray.objects(): List<JSONObject> = List(length()) { getJSONObject(it) }
}
