package com.sen.password_vault.autofill

import android.app.PendingIntent
import android.app.assist.AssistStructure
import android.content.Intent
import android.os.Build
import android.os.CancellationSignal
import android.service.autofill.AutofillService
import android.service.autofill.Dataset
import android.service.autofill.FillCallback
import android.service.autofill.FillRequest
import android.service.autofill.FillResponse
import android.service.autofill.SaveCallback
import android.service.autofill.SaveRequest
import android.util.Log
import android.view.autofill.AutofillValue
import android.widget.RemoteViews
import androidx.annotation.RequiresApi
import com.sen.password_vault.MainActivity

private const val TAG = "PV_AutofillService"

/**
 * Password Vault AutofillService
 *
 * 工作流程：
 * 1. 接收系统 FillRequest，用 StructureParser 识别用户名 / 密码字段
 * 2. 用 DbHelper 从加密数据库直接读取匹配凭据（不启动 Flutter Engine）
 * 3a. 若有凭据：以 Dataset 列表形式返回建议
 * 3b. 若 Vault 未解锁（密钥不可用）或无匹配：返回"打开 Password Vault"认证 Intent
 *
 * 前提：用户已在主 App 中设置生物识别（密钥会保存到 EncryptedSharedPreferences）
 */
@RequiresApi(Build.VERSION_CODES.O)
class VaultAutofillService : AutofillService() {

    override fun onFillRequest(
        request: FillRequest,
        cancellationSignal: CancellationSignal,
        callback: FillCallback,
    ) {
        // 顶层兜底：DbHelper 可能因 SQLCipher 密钥读取失败、数据库文件损坏、
        // EncryptedSharedPreferences Keystore 不可用等原因抛出异常。
        // 若异常未被捕获，系统会把 AutofillService 标记为不稳定并暂停调用，
        // 需要用户重新在系统设置里启用。故此处所有异常都降级为 null 响应。
        try {
            handleFillRequest(request, callback)
        } catch (e: Throwable) {
            Log.e(TAG, "onFillRequest failed: ${e.message}", e)
            try {
                callback.onSuccess(null)
            } catch (inner: Throwable) {
                Log.e(TAG, "Failed to report null fill response: ${inner.message}", inner)
            }
        }
    }

    private fun handleFillRequest(
        request: FillRequest,
        callback: FillCallback,
    ) {
        val structure = request.fillContexts.lastOrNull()?.structure ?: run {
            callback.onSuccess(null)
            return
        }

        // 解析 UI 结构
        val parsed = StructureParser(structure).parse()
        if (parsed.usernameId == null && parsed.passwordId == null) {
            callback.onSuccess(null)
            return
        }

        // 查询数据库（DbHelper 可能抛异常，由外层 try-catch 兜底）
        val dbHelper = DbHelper(applicationContext)
        val credentials = try {
            dbHelper.findCredentials(parsed.packageName, parsed.webDomain)
        } catch (e: Throwable) {
            Log.w(TAG, "findCredentials failed, falling back to auth prompt: ${e.message}")
            emptyList()
        }

        if (credentials.isEmpty()) {
            // 未找到凭据或 Vault 锁定：提示用户打开 App 解锁后再试
            val authResponse = buildAuthResponse(parsed) ?: run {
                callback.onSuccess(null)
                return
            }
            callback.onSuccess(authResponse)
            return
        }

        // 构建填充响应
        val responseBuilder = FillResponse.Builder()
        for (cred in credentials) {
            val dataset = buildDataset(parsed, cred) ?: continue
            responseBuilder.addDataset(dataset)
        }
        callback.onSuccess(responseBuilder.build())
    }

    override fun onSaveRequest(request: SaveRequest, callback: SaveCallback) {
        // Phase 5 后续：检测新密码并提示保存
        try {
            callback.onSuccess()
        } catch (e: Throwable) {
            Log.e(TAG, "onSaveRequest failed: ${e.message}", e)
        }
    }

    // ── Dataset 构建 ───────────────────────────────────────────────

    private fun buildDataset(parsed: ParsedStructure, cred: Credential): Dataset? {
        val datasetBuilder = Dataset.Builder()
        var hasField = false

        parsed.usernameId?.let { id ->
            val label = cred.username.ifBlank { cred.title }
            datasetBuilder.setValue(
                id,
                AutofillValue.forText(cred.username),
                buildPresentation("$label  —  ${cred.title}"),
            )
            hasField = true
        }

        parsed.passwordId?.let { id ->
            datasetBuilder.setValue(
                id,
                AutofillValue.forText(cred.password),
                buildPresentation("密码  •  ${cred.title}"),
            )
            hasField = true
        }

        return if (hasField) datasetBuilder.build() else null
    }

    /**
     * 当 Vault 锁定时，返回一个需要认证才能填充的 FillResponse。
     * 用户点击建议后会跳转到主 App 解锁，解锁后由系统重新触发 FillRequest。
     */
    private fun buildAuthResponse(parsed: ParsedStructure): FillResponse? {
        val usernameId = parsed.usernameId ?: parsed.passwordId ?: return null

        val authIntent = Intent(applicationContext, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            putExtra("autofill_auth", true)
        }
        val pendingIntent = PendingIntent.getActivity(
            applicationContext,
            0,
            authIntent,
            PendingIntent.FLAG_MUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )

        val authDataset = Dataset.Builder(buildPresentation("打开 Password Vault 解锁"))
            .setValue(usernameId, null)
            .build()

        return FillResponse.Builder()
            .addDataset(authDataset)
            .setAuthentication(
                arrayOf(usernameId),
                pendingIntent.intentSender,
                buildPresentation("Password Vault"),
            )
            .build()
    }

    // ── 工具方法 ───────────────────────────────────────────────────

    /**
     * 创建下拉建议中显示的 RemoteViews。
     * 使用系统内置 simple_list_item_1 布局保持最大兼容性。
     */
    private fun buildPresentation(text: String): RemoteViews {
        return RemoteViews(packageName, android.R.layout.simple_list_item_1).also { rv ->
            rv.setTextViewText(android.R.id.text1, text)
        }
    }
}
