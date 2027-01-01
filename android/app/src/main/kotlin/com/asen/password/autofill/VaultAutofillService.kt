package com.asen.password.autofill

import android.app.PendingIntent
import android.content.Intent
import android.net.Uri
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
import android.view.autofill.AutofillId
import android.view.autofill.AutofillValue
import android.widget.RemoteViews
import androidx.annotation.RequiresApi
import java.util.UUID
import java.util.concurrent.Executors

private const val TAG = "PV_AutofillService"

/**
 * Keystow AutofillService
 *
 * 1. 用 StructureParser 识别用户名 / 密码输入框，或者用户点的验证码框
 * 2. 用 DbHelper 找出网址和请求方对得上的登录条目（不启动 Flutter Engine）。只有签名对得上的
 *    受信浏览器（[TrustedBrowsers]）上报的网页域名才算数；其他 App 自己的界面按
 *    `androidapp://包名` 匹配，App 里打开的网页不给建议
 * 3. 下拉列表只显示标题和用户名；用户选中一条后，先在 [AutofillAuthActivity] 里过生物识别，
 *    通过了才解密密码或算出验证码并填入。验证码不在下拉列表里显示，否则等于不用认证就能看
 *
 * 前提：用户在主 App 里开了生物识别解锁（密钥才会存进 EncryptedSharedPreferences）。
 * 没开或没有对得上的条目时不给任何建议。
 */
@RequiresApi(Build.VERSION_CODES.O)
class VaultAutofillService : AutofillService() {

    /** 找条目要解密全部登录，不能占着主线程。一次只处理一个请求，每个请求自己开库、关库 */
    private val executor = Executors.newSingleThreadExecutor()

    override fun onDestroy() {
        executor.shutdown()
        super.onDestroy()
    }

    override fun onFillRequest(
        request: FillRequest,
        cancellationSignal: CancellationSignal,
        callback: FillCallback,
    ) {
        executor.execute {
            // 异常没接住的话，系统会把服务标记为不稳定、暂停调用，所以一律降级为不给建议
            val response = try {
                buildResponse(request, cancellationSignal)
            } catch (e: Throwable) {
                Log.e(TAG, "onFillRequest failed: ${e.javaClass.simpleName}")
                null
            }
            // 取消了的请求系统不再等结果
            if (cancellationSignal.isCanceled) return@execute
            // 只能回调一次，失败了也不再补一次
            try {
                callback.onSuccess(response)
            } catch (e: Throwable) {
                Log.e(TAG, "Failed to report fill response: ${e.javaClass.simpleName}")
            }
        }
    }

    private fun buildResponse(
        request: FillRequest,
        cancellationSignal: CancellationSignal,
    ): FillResponse? {
        if (cancellationSignal.isCanceled) return null
        val context = request.fillContexts.lastOrNull() ?: return null
        // Android 10 起系统直接告诉我们用户点的是哪个框，比自己从结构里找聚焦节点可靠
        val focusedId = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) context.focusedId else null
        val requester = context.structure.requesterPackage()
        val parsed = StructureParser(context.structure.windowRoots(), focusedId).parse()
        val kind =
            if (parsed.oneTimeCodeId != null) FillKind.ONE_TIME_CODE else FillKind.PASSWORD
        if (kind == FillKind.PASSWORD && parsed.usernameId == null && parsed.passwordId == null) {
            return null
        }
        // 自己的界面不填
        if (requester == packageName) return null

        // webDomain 是请求方自己填的，任何 App 都能声称在显示某个网站，只信白名单里的浏览器。
        // 其他 App 里的网页也不能按包名给：那是 App 自己的账号，会填进别人的网页
        if (parsed.webDomain != null &&
            !TrustedBrowsers.isTrusted(applicationContext, requester)
        ) {
            return null
        }

        val candidates = try {
            DbHelper(applicationContext).findCandidates(
                requester,
                parsed.webDomain,
                kind,
                cancellationSignal::isCanceled,
            )
        } catch (e: Throwable) {
            Log.w(TAG, "findCandidates failed: ${e.javaClass.simpleName}")
            emptyList()
        }.filter {
            // 分两步登录的第一页只有账号框，没存用户名的条目没有东西可填
            kind == FillKind.ONE_TIME_CODE || parsed.passwordId != null || it.username.isNotBlank()
        }
        if (candidates.isEmpty()) return null

        val response = FillResponse.Builder()
        // 请求 id 只在一个会话里唯一，再加一个随机值，保证不同响应的 PendingIntent 不会撞上
        val responseKey = "${request.id}-${UUID.randomUUID()}"
        candidates.forEachIndexed { index, candidate ->
            response.addDataset(buildLockedDataset(requester, parsed, candidate, responseKey, index))
        }
        return response.build()
    }

    override fun onSaveRequest(request: SaveRequest, callback: SaveCallback) {
        // 没有声明 SaveInfo，正常不会走到这里
        try {
            callback.onSuccess()
        } catch (e: Throwable) {
            Log.e(TAG, "onSaveRequest failed: ${e.javaClass.simpleName}")
        }
    }

    /** 不带值的条目，选中后要先认证 */
    @Suppress("DEPRECATION") // Dataset.Builder(RemoteViews) 在 33 起废弃，但要兼容到 26
    private fun buildLockedDataset(
        requester: String,
        parsed: ParsedStructure<AutofillId>,
        candidate: Candidate,
        responseKey: String,
        index: Int,
    ): Dataset {
        val label = datasetLabel(candidate.title, candidate.username)
        val intent = Intent(applicationContext, AutofillAuthActivity::class.java).apply {
            // 每个响应的每一条都要不同的 data，否则 PendingIntent 会被合并成同一个，
            // extras 被后来的请求覆盖（比如分屏时两个表单同时请求同一条）
            data = Uri.parse(
                "pvautofill://response/$responseKey/$index/${Uri.encode(candidate.id)}",
            )
            putExtra(AutofillAuthActivity.EXTRA_ITEM_ID, candidate.id)
            putExtra(AutofillAuthActivity.EXTRA_ITEM_TITLE, candidate.title)
            putExtra(AutofillAuthActivity.EXTRA_ITEM_LABEL, label)
            putExtra(AutofillAuthActivity.EXTRA_PACKAGE, requester)
            putExtra(AutofillAuthActivity.EXTRA_WEB_DOMAIN, parsed.webDomain)
            putExtra(AutofillAuthActivity.EXTRA_USERNAME_ID, parsed.usernameId)
            putExtra(AutofillAuthActivity.EXTRA_PASSWORD_ID, parsed.passwordId)
            putExtra(AutofillAuthActivity.EXTRA_ONE_TIME_CODE_ID, parsed.oneTimeCodeId)
        }
        // 系统启动认证页时要往 Intent 里补数据，必须是 MUTABLE
        val pendingIntent = PendingIntent.getActivity(
            applicationContext,
            index,
            intent,
            PendingIntent.FLAG_MUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )

        val dataset = Dataset.Builder(buildPresentation(label))
        // 用户名不是机密，下拉列表里本来就显示。给它填上值，系统才能在用户名框已有内容
        // 或用户开始输入时按前缀过滤，不然这些条目会被直接藏掉。密码要认证后才给
        parsed.usernameId?.let {
            dataset.setValue(
                it,
                candidate.username.takeIf { u -> u.isNotBlank() }?.let(AutofillValue::forText),
            )
        }
        parsed.passwordId?.let { dataset.setValue(it, null) }
        parsed.oneTimeCodeId?.let { dataset.setValue(it, null) }
        dataset.setAuthentication(pendingIntent.intentSender)
        return dataset.build()
    }

    private fun buildPresentation(text: String): RemoteViews =
        RemoteViews(packageName, android.R.layout.simple_list_item_1).also { rv ->
            rv.setTextViewText(android.R.id.text1, text)
        }
}

/** 下拉列表里一条的文字：标题加用户名 */
internal fun datasetLabel(title: String, username: String): String =
    if (username.isBlank()) title else "$title  ·  $username"
