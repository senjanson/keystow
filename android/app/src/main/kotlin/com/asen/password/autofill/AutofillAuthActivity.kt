package com.asen.password.autofill

import android.app.Activity
import android.content.ClipData
import android.content.ClipDescription
import android.content.ClipboardManager
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.os.PersistableBundle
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
import com.asen.password.R

private const val TAG = "PV_AutofillAuth"

/**
 * 自动填充选中一条后的认证页：过了生物识别才解密密码或算出验证码，作为 Dataset 交回系统填入。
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
            .setTitle(
                getString(
                    if (oneTimeCodeId() != null) {
                        R.string.autofill_auth_title_code
                    } else {
                        R.string.autofill_auth_title
                    },
                ),
            )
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
        val oneTimeCodeId = oneTimeCodeId()
        val kind = if (oneTimeCodeId != null) FillKind.ONE_TIME_CODE else FillKind.PASSWORD

        // 解密几毫秒到几十毫秒，放到后台线程，免得卡住提示框收起的动画
        Thread {
            val credential = try {
                DbHelper(applicationContext)
                    .loadCredential(itemId, packageName, webDomain, kind)
            } catch (e: Throwable) {
                Log.w(TAG, "loadCredential failed: ${e.javaClass.simpleName}")
                null
            }
            // 分两步登录的第一页只填用户名，这时不复制，免得盖掉剪贴板里的内容
            val copyCode = kind == FillKind.PASSWORD && passwordId != null &&
                AutofillOptions.read(filesDir).copyOneTimeCode
            runOnUiThread {
                if (credential == null) {
                    Toast.makeText(this, R.string.autofill_load_failed, Toast.LENGTH_SHORT).show()
                } else {
                    val dataset = if (oneTimeCodeId != null) {
                        buildCodeDataset(credential, oneTimeCodeId)
                    } else {
                        buildDataset(credential, usernameId, passwordId)
                    }
                    if (dataset != null) {
                        if (copyCode) {
                            credential.totp?.let { copyCode(it.code(System.currentTimeMillis())) }
                        }
                        setResult(
                            Activity.RESULT_OK,
                            resultIntent(dataset, once = oneTimeCodeId != null),
                        )
                    }
                }
                finish()
            }
        }.start()
    }

    /**
     * [once]：只填这一次，不替换下拉里锁着的那条。验证码过一会儿就失效，替换了的话，同一页
     * 再点一次填的还是旧的。Android 12 起有效，更早的系统没有这个开关
     */
    private fun resultIntent(dataset: Dataset, once: Boolean): Intent {
        val intent = Intent().putExtra(AutofillManager.EXTRA_AUTHENTICATION_RESULT, dataset)
        if (once && Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            intent.putExtra(AutofillManager.EXTRA_AUTHENTICATION_RESULT_EPHEMERAL_DATASET, true)
        }
        return intent
    }

    @Suppress("DEPRECATION") // 兼容到 26
    private fun buildDataset(
        credential: Credential,
        usernameId: AutofillId?,
        passwordId: AutofillId?,
    ): Dataset? {
        val values = valuesToFill(credential, usernameId, passwordId)
        if (values.isEmpty()) return null
        val dataset = Dataset.Builder(presentation(credential))
        for ((id, text) in values) dataset.setValue(id, AutofillValue.forText(text))
        return dataset.build()
    }

    /** 这一刻的验证码；[credential] 是按验证码取的，一定有配置 */
    @Suppress("DEPRECATION") // 兼容到 26
    private fun buildCodeDataset(credential: Credential, oneTimeCodeId: AutofillId): Dataset? {
        val code = credential.totp?.code(System.currentTimeMillis()) ?: return null
        return Dataset.Builder(presentation(credential))
            .setValue(oneTimeCodeId, AutofillValue.forText(code))
            .build()
    }

    /** 认证后系统用这条替换下拉里锁着的那条，本次会话里再聚焦还会显示，要有文字 */
    private fun presentation(credential: Credential): RemoteViews =
        RemoteViews(packageName, android.R.layout.simple_list_item_1).also {
            it.setTextViewText(
                android.R.id.text1,
                intent.getStringExtra(EXTRA_ITEM_LABEL) ?: datasetLabel(
                    intent.getStringExtra(EXTRA_ITEM_TITLE) ?: "",
                    credential.username,
                ),
            )
        }

    /**
     * 填密码时顺便复制验证码（设置里打开了才会走到）。和主 App 的复制一样标成敏感内容，
     * 系统的剪贴板预览不显示明文。这个页面马上就关，没法定时清除，靠系统自己过期
     */
    private fun copyCode(code: String) {
        val clip = ClipData.newPlainText("", code)
        val sensitiveKey =
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                ClipDescription.EXTRA_IS_SENSITIVE
            } else {
                "android.content.extra.IS_SENSITIVE"
            }
        clip.description.extras = PersistableBundle().apply { putBoolean(sensitiveKey, true) }
        try {
            getSystemService(ClipboardManager::class.java).setPrimaryClip(clip)
        } catch (e: Exception) {
            // 复制不了也不影响填密码
            Log.w(TAG, "copyCode failed: ${e.javaClass.simpleName}")
        }
    }

    private fun oneTimeCodeId(): AutofillId? = autofillIdExtra(EXTRA_ONE_TIME_CODE_ID)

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
        const val EXTRA_ONE_TIME_CODE_ID = "one_time_code_id"
    }
}

/** 每个框填什么。条目没存用户名时不碰账号框，不然会清空用户已经填好的账号 */
internal fun <Id> valuesToFill(
    credential: Credential,
    usernameId: Id?,
    passwordId: Id?,
): List<Pair<Id, String>> = listOfNotNull(
    usernameId?.takeIf { credential.username.isNotBlank() }?.let { it to credential.username },
    passwordId?.let { it to credential.password },
)
