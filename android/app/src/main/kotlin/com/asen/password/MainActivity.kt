package com.asen.password

import android.content.ContentUris
import android.content.ContentValues
import android.os.Build
import android.os.Bundle
import android.os.Environment
import android.provider.MediaStore
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException

// 生物识别弹窗要求 FragmentActivity，用 FlutterActivity 时一律失败
class MainActivity : FlutterFragmentActivity() {
    /**
     * 前台是否禁止截屏和录屏（FLAG_SECURE）。默认禁止；用户在设置里允许截屏后，解锁时由
     * Dart 经 screen_security 通道关掉，锁定时再打开。
     */
    private var secureScreen = true

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // 首帧前就加上，解锁前的界面和启动过程也不能被截屏
        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        // Android 13 起可以只禁止任务切换器的缩略图，不影响用户自己截屏
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            setRecentsScreenshotEnabled(false)
        }
    }

    // Android 12 及以下没有 setRecentsScreenshotEnabled：离开前台时临时加 FLAG_SECURE，
    // 任务切换器的缩略图就是黑的；回到前台时只有用户允许截屏才去掉
    override fun onPause() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        }
        super.onPause()
    }

    override fun onResume() {
        super.onResume()
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU && !secureScreen) {
            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.sen.password_vault/backup_storage",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                // 密码库锁定时关掉还开着的分享面板。编号和 share_plus 的
                // ShareSuccessManager.ACTIVITY_CODE 一致，关掉后它自己会回调
                "dismissShareSheet" -> {
                    finishActivity(SHARE_REQUEST_CODE)
                    result.success(true)
                }
                "getAndroidPublicBackupDir" -> result.success(getPublicBackupDirPath())
                "writeAndroidPublicAutoBackup" -> {
                    val fileName = call.argument<String>("fileName")
                    val bytes = call.argument<ByteArray>("bytes")
                    val rotation = BackupRotation(
                        vaultId = call.argument<String>("vaultId") ?: "",
                        justWritten = fileName ?: "",
                        keepRecent = call.argument<Int>("keepRecent") ?: 3,
                        keepDays = call.argument<Int>("keepDays") ?: 7,
                    )
                    if (fileName.isNullOrBlank() || bytes == null) {
                        result.error("invalid_args", "fileName/bytes 缺失", null)
                        return@setMethodCallHandler
                    }
                    try {
                        result.success(writeAndroidPublicAutoBackup(fileName, bytes, rotation))
                    } catch (e: Exception) {
                        result.error("write_failed", e.message, null)
                    }
                }

                "listAndroidPublicBackups" -> {
                    try {
                        result.success(listPublicBackups())
                    } catch (e: Exception) {
                        result.error("list_failed", e.message, null)
                    }
                }

                "readAndroidPublicBackup" -> {
                    val id = call.argument<String>("id")
                    if (id.isNullOrBlank()) {
                        result.error("invalid_args", "id 缺失", null)
                        return@setMethodCallHandler
                    }
                    try {
                        result.success(readPublicBackup(id))
                    } catch (e: Exception) {
                        result.error("read_failed", e.message, null)
                    }
                }

                else -> result.notImplemented()
            }
        }
        registerSecurityChannels(flutterEngine)
    }

    // ── 剪贴板、截屏、自动填充状态 ─────────────────────────────────────
    // 这一段只用全限定类名、不加 import，和备份相关的改动分开，合并时不冲突

    private val clipboardChannelName = "com.sen.password_vault/clipboard"
    private val screenSecurityChannelName = "com.sen.password_vault/screen_security"
    private val autofillStatusChannelName = "com.sen.password_vault/autofill_status"
    private val biometricEnrollmentChannelName = "com.sen.password_vault/biometric_enrollment"

    private fun registerSecurityChannels(flutterEngine: FlutterEngine) {
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        val biometrics = StrongBiometrics(this)
        MethodChannel(messenger, biometricEnrollmentChannelName)
            .setMethodCallHandler { call, result ->
                if (biometrics.handle(call, result)) return@setMethodCallHandler
                if (call.method != "state") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                kotlin.concurrent.thread {
                    val state = BiometricEnrollment.current()
                    android.os.Handler(android.os.Looper.getMainLooper())
                        .post { result.success(state) }
                }
            }

        MethodChannel(messenger, clipboardChannelName).setMethodCallHandler { call, result ->
            when (call.method) {
                "setSensitiveText" -> {
                    val text = call.argument<String>("text")
                    if (text == null) {
                        result.error("invalid_args", "text 缺失", null)
                        return@setMethodCallHandler
                    }
                    try {
                        setSensitiveClip(text)
                        result.success(true)
                    } catch (e: Exception) {
                        // 不带 message：个别 ROM 的异常信息里可能有剪贴板内容
                        result.error("copy_failed", e.javaClass.simpleName, null)
                    }
                }

                else -> result.notImplemented()
            }
        }

        MethodChannel(messenger, screenSecurityChannelName).setMethodCallHandler { call, result ->
            when (call.method) {
                "setSecure" -> {
                    val secure = call.argument<Boolean>("secure") ?: true
                    applySecureScreen(secure)
                    result.success(null)
                }

                else -> result.notImplemented()
            }
        }

        MethodChannel(messenger, autofillStatusChannelName).setMethodCallHandler { call, result ->
            when (call.method) {
                "isEnabled" -> result.success(isAutofillServiceEnabled())
                "openSettings" -> result.success(openAutofillSettings())
                else -> result.notImplemented()
            }
        }

        // 扫码页相机权限被拒时的「去设置」（B19）
        MethodChannel(messenger, "com.sen.password_vault/app_settings").setMethodCallHandler { call, result ->
            when (call.method) {
                "openAppSettings" -> result.success(openAppDetailsSettings())
                else -> result.notImplemented()
            }
        }
    }

    /** 打开本 App 的系统应用详情页（权限在这里改） */
    private fun openAppDetailsSettings(): Boolean {
        return try {
            startActivity(
                android.content.Intent(
                    android.provider.Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                    android.net.Uri.fromParts("package", packageName, null),
                ).addFlags(android.content.Intent.FLAG_ACTIVITY_NEW_TASK),
            )
            true
        } catch (e: Exception) {
            false
        }
    }

    /**
     * 写入剪贴板并标记为敏感内容：Android 13 起系统的剪贴板预览只显示圆点，不显示明文；
     * 部分输入法的剪贴板历史也会跳过。标签和 Flutter 自带的 Clipboard.setData 一致。
     */
    private fun setSensitiveClip(text: String) {
        val clipboard = getSystemService(CLIPBOARD_SERVICE) as android.content.ClipboardManager
        val clip = android.content.ClipData.newPlainText("text label?", text)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            clip.description.extras = android.os.PersistableBundle().apply {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    putBoolean(android.content.ClipDescription.EXTRA_IS_SENSITIVE, true)
                } else {
                    // 13 以前没有这个常量，部分输入法认这个键
                    putBoolean("android.content.extra.IS_SENSITIVE", true)
                }
            }
        }
        clipboard.setPrimaryClip(clip)
    }

    private fun applySecureScreen(secure: Boolean) {
        secureScreen = secure
        if (secure) {
            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        } else {
            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
        }
    }

    private fun isAutofillServiceEnabled(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return false
        return try {
            val manager = getSystemService(android.view.autofill.AutofillManager::class.java)
            manager?.hasEnabledAutofillServices() ?: false
        } catch (e: Exception) {
            false
        }
    }

    /** 打开“选择自动填充服务”的系统页。本 App 已是自动填充服务时系统可能直接返回、不显示页面 */
    private fun openAutofillSettings(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return false
        return try {
            startActivity(
                android.content.Intent(android.provider.Settings.ACTION_REQUEST_SET_AUTOFILL_SERVICE)
                    .setData(android.net.Uri.parse("package:$packageName")),
            )
            true
        } catch (e: android.content.ActivityNotFoundException) {
            false
        } catch (e: SecurityException) {
            false
        }
    }

    private fun getPublicBackupDirPath(): String {
        val downloadsDir =
            Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS)
        return File(downloadsDir, PUBLIC_BACKUP_SUBDIR).absolutePath
    }

    /** 经 MediaStore 写入公共 Downloads：不需要存储权限，卸载后文件仍保留（minSdk 29）。 */
    private fun writeAndroidPublicAutoBackup(
        fileName: String,
        bytes: ByteArray,
        rotation: BackupRotation,
    ): Boolean {
        val resolver = applicationContext.contentResolver
        val values = ContentValues().apply {
            put(MediaStore.MediaColumns.DISPLAY_NAME, fileName)
            put(MediaStore.MediaColumns.MIME_TYPE, "application/octet-stream")
            put(MediaStore.MediaColumns.RELATIVE_PATH, PUBLIC_BACKUP_RELATIVE_PATH)
            put(MediaStore.MediaColumns.IS_PENDING, 1)
        }
        val collection = MediaStore.Downloads.EXTERNAL_CONTENT_URI
        val uri = resolver.insert(collection, values) ?: return false

        try {
            resolver.openOutputStream(uri)?.use { output ->
                output.write(bytes)
                output.flush()
            } ?: throw IOException("无法打开备份输出流")

            val completed = ContentValues().apply {
                put(MediaStore.MediaColumns.IS_PENDING, 0)
            }
            resolver.update(uri, completed, null, null)
            rotateMediaStoreBackups(rotation)
            return true
        } catch (e: Exception) {
            resolver.delete(uri, null, null)
            throw e
        }
    }

    private fun rotateMediaStoreBackups(rotation: BackupRotation) {
        val resolver = applicationContext.contentResolver
        val collection = MediaStore.Downloads.EXTERNAL_CONTENT_URI
        val projection = arrayOf(
            MediaStore.MediaColumns._ID,
            MediaStore.MediaColumns.DISPLAY_NAME,
        )
        val selection = "$IN_PUBLIC_BACKUP_DIR AND ${MediaStore.MediaColumns.DISPLAY_NAME} LIKE ?"
        val selectionArgs = arrayOf("$PUBLIC_BACKUP_RELATIVE_PATH/", "pv_auto_%.pvbak")
        val idsByName = mutableMapOf<String, MutableList<Long>>()

        resolver.query(
            collection,
            projection,
            selection,
            selectionArgs,
            null,
        )?.use { cursor ->
            while (cursor.moveToNext()) {
                val name = cursor.getString(1) ?: continue
                idsByName.getOrPut(name) { mutableListOf() }.add(cursor.getLong(0))
            }
        }

        rotation.selectToDelete(idsByName.keys).forEach { name ->
            idsByName[name]?.forEach { id ->
                resolver.delete(ContentUris.withAppendedId(collection, id), null, null)
            }
        }
    }

    /**
     * 列出公共目录 Downloads/PasswordVault Backups 里的 .pvbak（恢复页用）。
     * 每项：id（读文件时传回来）、name、size、modified（毫秒）。
     * MediaStore 只返回本次安装写入的文件，重装前的文件要让用户用“选择文件”自己选。
     */
    private fun listPublicBackups(): List<Map<String, Any>> {
        val entries = mutableListOf<Map<String, Any>>()
        val projection = arrayOf(
            MediaStore.MediaColumns._ID,
            MediaStore.MediaColumns.DISPLAY_NAME,
            MediaStore.MediaColumns.SIZE,
            MediaStore.MediaColumns.DATE_MODIFIED,
        )
        val selection = "$IN_PUBLIC_BACKUP_DIR AND ${MediaStore.MediaColumns.DISPLAY_NAME} LIKE ?"
        val selectionArgs = arrayOf("$PUBLIC_BACKUP_RELATIVE_PATH/", "%.pvbak")
        applicationContext.contentResolver.query(
            MediaStore.Downloads.EXTERNAL_CONTENT_URI,
            projection,
            selection,
            selectionArgs,
            null,
        )?.use { cursor ->
            while (cursor.moveToNext()) {
                val name = cursor.getString(1) ?: continue
                entries.add(
                    mapOf(
                        "id" to "ms:${cursor.getLong(0)}",
                        "name" to name,
                        "size" to cursor.getLong(2),
                        "modified" to cursor.getLong(3) * 1000,
                    )
                )
            }
        }
        return entries
    }

    private fun readPublicBackup(id: String): ByteArray? {
        if (!id.startsWith("ms:")) return null
        val rowId = id.removePrefix("ms:").toLongOrNull() ?: return null
        val uri = ContentUris.withAppendedId(MediaStore.Downloads.EXTERNAL_CONTENT_URI, rowId)
        return applicationContext.contentResolver.openInputStream(uri)?.use { it.readBytes() }
    }

    /**
     * 自动备份轮转规则，和 Dart 侧 lib/features/settings/data/backup_rotation.dart 的
     * selectBackupsToDelete 保持一致：
     * - 只看本库按新命名写的文件 pv_auto_u<UTC 时间戳>_<vaultId>.pvbak，
     *   别的库和旧命名（不带库 ID）的文件一律不删；
     * - 保留最近 [keepRecent] 份，再加最近 [keepDays] 个有备份的日子（文件名里的
     *   UTC 日期）各自最新的一份；
     * - 刚写入的 [justWritten] 永远不删（系统时间回拨时它的时间戳比已有的旧）。
     */
    private class BackupRotation(
        val vaultId: String,
        val justWritten: String,
        val keepRecent: Int,
        val keepDays: Int,
    ) {
        fun selectToDelete(names: Collection<String>): List<String> {
            if (!VAULT_ID_REGEX.matches(vaultId)) return emptyList()
            val ownRegex = Regex(
                "^pv_auto_u\\d{4}-\\d{2}-\\d{2}T\\d{2}-\\d{2}-\\d{2}-\\d{3}-\\d{4}_" +
                    Regex.escape(vaultId) + "\\.pvbak$"
            )
            // 时间戳定长，文件名排序就是时间顺序；最新的在前
            val own = names.filter { ownRegex.matches(it) }.distinct().sortedDescending()
            val keep = own.take(keepRecent).toMutableSet()
            val days = mutableSetOf<String>()
            for (name in own) {
                // pv_auto_u 之后的 10 个字符是 UTC 日期 yyyy-MM-dd
                val day = name.substring(9, 19)
                if (day in days) continue
                if (days.size >= keepDays) break
                days.add(day)
                keep.add(name)
            }
            keep.add(justWritten)
            return own.filter { it !in keep }
        }
    }

    private companion object {
        const val SHARE_REQUEST_CODE = 0x5873
        val VAULT_ID_REGEX = Regex("^[0-9a-f]{12}$")
        const val PUBLIC_BACKUP_SUBDIR = "PasswordVault Backups"
        val PUBLIC_BACKUP_RELATIVE_PATH =
            "${Environment.DIRECTORY_DOWNLOADS}/$PUBLIC_BACKUP_SUBDIR"

        // 系统存的 RELATIVE_PATH 以斜杠结尾。要整个相等：按开头匹配的话，用户挪进子文件夹
        // 存档的备份也会被轮转删掉。LIKE 不带通配符就是不分大小写的相等
        const val IN_PUBLIC_BACKUP_DIR = "${MediaStore.MediaColumns.RELATIVE_PATH} LIKE ?"
    }
}
