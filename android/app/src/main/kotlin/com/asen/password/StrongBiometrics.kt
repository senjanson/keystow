package com.asen.password

import androidx.biometric.BiometricManager
import androidx.biometric.BiometricManager.Authenticators.BIOMETRIC_STRONG
import androidx.biometric.BiometricManager.Authenticators.BIOMETRIC_WEAK
import androidx.biometric.BiometricPrompt
import androidx.core.content.ContextCompat
import androidx.fragment.app.FragmentActivity
import androidx.lifecycle.DefaultLifecycleObserver
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.LifecycleOwner
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/** 这台设备上的生物识别能不能用来解锁 */
enum class BiometricLevel {
    /** 录入了安全等级为 strong 的，能用 */
    STRONG,

    /** 有 strong 的硬件，还没录入 */
    NOT_ENROLLED,

    /** 只录入了安全等级低的（多半是普通人脸识别） */
    WEAK_ONLY,
    NONE;

    companion object {
        /** 参数是 [BiometricManager.canAuthenticate] 对两个等级的回答 */
        fun of(strong: Int, weak: Int): BiometricLevel = when (strong) {
            BiometricManager.BIOMETRIC_SUCCESS -> STRONG
            BiometricManager.BIOMETRIC_ERROR_NONE_ENROLLED ->
                if (weak == BiometricManager.BIOMETRIC_SUCCESS) WEAK_ONLY else NOT_ENROLLED

            BiometricManager.BIOMETRIC_ERROR_NO_HARDWARE,
            BiometricManager.BIOMETRIC_ERROR_UNSUPPORTED,
            BiometricManager.BIOMETRIC_STATUS_UNKNOWN,
            -> if (weak == BiometricManager.BIOMETRIC_SUCCESS) WEAK_ONLY else NONE

            // 暂时不可用、要先装系统更新：不代表只有低等级的
            else -> NONE
        }
    }
}

/**
 * 主 App 的生物识别解锁，只认 strong，和自动填充的认证页一致。
 *
 * local_auth 插件也接受低等级的人脸识别：那种多半用照片就能骗过，新录入时系统也
 * 不通知应用（见 [BiometricEnrollment]）。
 */
class StrongBiometrics(private val activity: FragmentActivity) {
    private var running: Session? = null

    /** 处理了返回 true */
    fun handle(call: MethodCall, result: MethodChannel.Result): Boolean {
        when (call.method) {
            "level" -> result.success(level().name)
            "authenticate" -> authenticate(call, result)
            else -> return false
        }
        return true
    }

    private fun level(): BiometricLevel {
        val manager = BiometricManager.from(activity)
        return BiometricLevel.of(
            strong = manager.canAuthenticate(BIOMETRIC_STRONG),
            weak = manager.canAuthenticate(BIOMETRIC_WEAK),
        )
    }

    private fun authenticate(call: MethodCall, result: MethodChannel.Result) {
        if (running != null) {
            result.success(false)
            return
        }
        val info = BiometricPrompt.PromptInfo.Builder()
            .setTitle(call.argument<String>("title").orEmpty())
            .setSubtitle(call.argument<String>("subtitle"))
            .setDescription(call.argument<String>("reason"))
            .setNegativeButtonText(call.argument<String>("cancel").orEmpty())
            .setAllowedAuthenticators(BIOMETRIC_STRONG)
            .setConfirmationRequired(true)
            .build()
        running = Session(info) { ok ->
            running = null
            result.success(ok)
        }.also { it.start() }
    }

    /** 一次认证，必定回答一次 */
    private inner class Session(
        private val info: BiometricPrompt.PromptInfo,
        private val finish: (Boolean) -> Unit,
    ) : BiometricPrompt.AuthenticationCallback(), DefaultLifecycleObserver {
        private val executor = ContextCompat.getMainExecutor(activity)
        private val prompt = BiometricPrompt(activity, executor, this)
        private var done = false

        /**
         * 弹出后切到过后台，或者要弹的时候已经不在前台。前一种系统会取消弹窗，后一种
         * 弹不出来、也没有回调，都要等回到前台再弹
         */
        private var interrupted = false

        private val resumed get() =
            activity.lifecycle.currentState.isAtLeast(Lifecycle.State.RESUMED)

        fun start() {
            interrupted = !resumed
            activity.lifecycle.addObserver(this)
            if (!interrupted) prompt.authenticate(info)
        }

        private fun complete(ok: Boolean) {
            if (done) return
            done = true
            activity.lifecycle.removeObserver(this)
            finish(ok)
        }

        override fun onAuthenticationSucceeded(result: BiometricPrompt.AuthenticationResult) =
            complete(true)

        override fun onAuthenticationError(errorCode: Int, errString: CharSequence) {
            if (errorCode != BiometricPrompt.ERROR_CANCELED || !interrupted) {
                complete(false)
                return
            }
            // 取消的通知可能在回到前台之后才到，那时 onResume 里那次没弹出来
            if (resumed) {
                interrupted = false
                show()
            }
        }

        override fun onPause(owner: LifecycleOwner) {
            interrupted = true
        }

        override fun onResume(owner: LifecycleOwner) {
            if (interrupted) show()
        }

        override fun onDestroy(owner: LifecycleOwner) = complete(false)

        /** 还在回调里，不能直接弹。弹窗还在时再调没有作用 */
        private fun show() = executor.execute { if (!done) prompt.authenticate(info) }
    }
}
