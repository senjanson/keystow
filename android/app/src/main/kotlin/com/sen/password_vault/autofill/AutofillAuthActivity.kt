package com.sen.password_vault.autofill

import android.app.Activity
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.service.autofill.Dataset
import android.util.Log
import android.view.WindowManager
import android.view.autofill.AutofillId
import android.view.autofill.AutofillManager
import android.view.autofill.AutofillValue
import android.widget.RemoteViews
import android.widget.Toast
import androidx.annotation.RequiresApi
import androidx.biometric.BiometricManager
import androidx.biometric.BiometricManager.Authenticators.BIOMETRIC_STRONG
import androidx.biometric.BiometricPrompt
import androidx.core.content.ContextCompat
import androidx.fragment.app.FragmentActivity
import com.sen.password_vault.R

private const val TAG = "PV_AutofillAuth"

/**
 * 自动填充选中一条后的认证页：过了生物识别才解密密码，作为 Dataset 交回系统填入。
 *
 * 和 App 内的生物识别解锁一样不接受锁屏密码：知道锁屏密码的人不能借此拿到保存的密码。
 * 弹窗上写明请求方 App 和网站，用户能看出是谁在要这条密码。
 *
 * 不导出，只能由 [VaultAutofillService] 交给系统的 PendingIntent 启动。
 */
@RequiresApi(Build.VERSION_CODES.O)
class AutofillAuthActivity : FragmentActivity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        setResult(Activity.RESULT_CANCELED)
        // 清单里声明了能自己处理的配置变化，正常不会重建。真被重建了（比如进程被回收后
        // 恢复），认证和解密的进度都接不上，直接取消，让用户重新选一次
        if (savedInstanceState != null) {
            finish()
            return
        }

        if (intent.getStringExtra(EXTRA_ITEM_ID) == null) {
            finish()
            return
        }

        val status = BiometricManager.from(this).canAuthenticate(AUTHENTICATORS)
        if (status != BiometricManager.BIOMETRIC_SUCCESS) {
            Toast.makeText(this, R.string.autofill_needs_biometric, Toast.LENGTH_LONG).show()
            finish()
            return
        }

        val info = BiometricPrompt.PromptInfo.Builder()
            .setTitle(getString(R.string.autofill_auth_title))
            .setSubtitle(intent.getStringExtra(EXTRA_ITEM_TITLE) ?: "")
            .setDescription(requesterDescription())
            .setAllowedAuthenticators(AUTHENTICATORS)
            // 不带 DEVICE_CREDENTIAL 时必须有取消按钮，否则 build() 抛异常
            .setNegativeButtonText(getString(android.R.string.cancel))
            .build()
        attachPrompt().authenticate(info)
    }

    /** 弹窗说明：请求方 App 名（附包名，防止同名 App 冒充）和网站（只有受信浏览器才有） */
    private fun requesterDescription(): String {
        val requester = intent.getStringExtra(EXTRA_PACKAGE) ?: return ""
        val lines = mutableListOf(getString(R.string.autofill_auth_requester, appLabel(requester)))
        trustedWebDomain(requester)?.let {
            lines.add(getString(R.string.autofill_auth_website, it))
        }
        return lines.joinToString("\n")
    }

    /** 请求方的 App 名。看不到这个包（Android 11 起的包可见性限制）时只显示包名 */
    private fun appLabel(requester: String): String = try {
        val pm = packageManager
        val label = pm.getApplicationLabel(pm.getApplicationInfo(requester, 0)).toString()
        if (label.isBlank() || label == requester) requester else "$label ($requester)"
    } catch (e: Exception) {
        requester
    }

    /**
     * 服务只给受信浏览器传网站域名，这里再核对一次请求方：Intent 虽然只由本 App 构造，
     * 解密前多查一次也不贵。
     */
    private fun trustedWebDomain(requester: String): String? =
        intent.getStringExtra(EXTRA_WEB_DOMAIN)
            ?.takeIf { it.isNotBlank() && TrustedBrowsers.isTrusted(this, requester) }

    private fun attachPrompt(): BiometricPrompt = BiometricPrompt(
        this,
        ContextCompat.getMainExecutor(this),
        object : BiometricPrompt.AuthenticationCallback() {
            override fun onAuthenticationSucceeded(result: BiometricPrompt.AuthenticationResult) {
                fillAndFinish()
            }

            override fun onAuthenticationError(errorCode: Int, errString: CharSequence) {
                finish()
            }
        },
    )

    private fun fillAndFinish() {
        val itemId = intent.getStringExtra(EXTRA_ITEM_ID)
        val packageName = intent.getStringExtra(EXTRA_PACKAGE)
        if (itemId == null || packageName == null) {
            finish()
            return
        }
        val webDomain = trustedWebDomain(packageName)
        val usernameId = autofillIdExtra(EXTRA_USERNAME_ID)
        val passwordId = autofillIdExtra(EXTRA_PASSWORD_ID)

        // 解密几毫秒到几十毫秒，放到后台线程，免得卡住提示框收起的动画
        Thread {
            val credential = try {
                DbHelper(applicationContext).loadCredential(itemId, packageName, webDomain)
            } catch (e: Throwable) {
                Log.w(TAG, "loadCredential failed: ${e.javaClass.simpleName}")
                null
            }
            runOnUiThread {
                if (credential == null) {
                    Toast.makeText(this, R.string.autofill_load_failed, Toast.LENGTH_SHORT).show()
                } else {
                    val dataset = buildDataset(credential, usernameId, passwordId)
                    if (dataset != null) {
                        setResult(
                            Activity.RESULT_OK,
                            Intent().putExtra(AutofillManager.EXTRA_AUTHENTICATION_RESULT, dataset),
                        )
                    }
                }
                finish()
            }
        }.start()
    }

    @Suppress("DEPRECATION") // 兼容到 26
    private fun buildDataset(
        credential: Credential,
        usernameId: AutofillId?,
        passwordId: AutofillId?,
    ): Dataset? {
        if (usernameId == null && passwordId == null) return null
        // 认证后系统用这条替换下拉里锁着的那条，本次会话里再聚焦还会显示，要有文字
        val presentation = RemoteViews(packageName, android.R.layout.simple_list_item_1)
        presentation.setTextViewText(
            android.R.id.text1,
            intent.getStringExtra(EXTRA_ITEM_LABEL)
                ?: datasetLabel(intent.getStringExtra(EXTRA_ITEM_TITLE) ?: "", credential.username),
        )
        val dataset = Dataset.Builder(presentation)
        usernameId?.let { dataset.setValue(it, AutofillValue.forText(credential.username)) }
        passwordId?.let { dataset.setValue(it, AutofillValue.forText(credential.password)) }
        return dataset.build()
    }

    @Suppress("DEPRECATION")
    private fun autofillIdExtra(name: String): AutofillId? =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            intent.getParcelableExtra(name, AutofillId::class.java)
        } else {
            intent.getParcelableExtra(name)
        }

    companion object {
        /** 只用强生物识别，不降级到锁屏密码（和 App 内解锁一致） */
        private const val AUTHENTICATORS = BIOMETRIC_STRONG

        const val EXTRA_ITEM_ID = "item_id"
        const val EXTRA_ITEM_TITLE = "item_title"
        const val EXTRA_ITEM_LABEL = "item_label"
        const val EXTRA_PACKAGE = "package"
        const val EXTRA_WEB_DOMAIN = "web_domain"
        const val EXTRA_USERNAME_ID = "username_id"
        const val EXTRA_PASSWORD_ID = "password_id"
    }
}
