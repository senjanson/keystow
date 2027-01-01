package com.asen.password

import androidx.biometric.BiometricManager.BIOMETRIC_ERROR_HW_UNAVAILABLE
import androidx.biometric.BiometricManager.BIOMETRIC_ERROR_NONE_ENROLLED
import androidx.biometric.BiometricManager.BIOMETRIC_ERROR_NO_HARDWARE
import androidx.biometric.BiometricManager.BIOMETRIC_ERROR_SECURITY_UPDATE_REQUIRED
import androidx.biometric.BiometricManager.BIOMETRIC_ERROR_UNSUPPORTED
import androidx.biometric.BiometricManager.BIOMETRIC_STATUS_UNKNOWN
import androidx.biometric.BiometricManager.BIOMETRIC_SUCCESS
import org.junit.Assert.assertEquals
import org.junit.Test

class BiometricLevelTest {
    @Test
    fun `录入了高等级的就能用`() {
        for (weak in listOf(BIOMETRIC_SUCCESS, BIOMETRIC_ERROR_NONE_ENROLLED)) {
            assertEquals(BiometricLevel.STRONG, BiometricLevel.of(BIOMETRIC_SUCCESS, weak))
        }
    }

    @Test
    fun `只录入了低等级的人脸`() {
        for (strong in listOf(
            BIOMETRIC_ERROR_NONE_ENROLLED,
            BIOMETRIC_ERROR_NO_HARDWARE,
            BIOMETRIC_ERROR_UNSUPPORTED,
            BIOMETRIC_STATUS_UNKNOWN,
        )) {
            assertEquals(BiometricLevel.WEAK_ONLY, BiometricLevel.of(strong, BIOMETRIC_SUCCESS))
        }
    }

    @Test
    fun `高等级的暂时不可用，不当成只有低等级`() {
        for (strong in listOf(
            BIOMETRIC_ERROR_HW_UNAVAILABLE,
            BIOMETRIC_ERROR_SECURITY_UPDATE_REQUIRED,
        )) {
            assertEquals(BiometricLevel.NONE, BiometricLevel.of(strong, BIOMETRIC_SUCCESS))
        }
    }

    @Test
    fun `什么都没录入`() {
        assertEquals(
            BiometricLevel.NOT_ENROLLED,
            BiometricLevel.of(BIOMETRIC_ERROR_NONE_ENROLLED, BIOMETRIC_ERROR_NONE_ENROLLED),
        )
        assertEquals(
            BiometricLevel.NONE,
            BiometricLevel.of(BIOMETRIC_ERROR_NO_HARDWARE, BIOMETRIC_ERROR_NO_HARDWARE),
        )
    }
}
