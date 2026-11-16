package com.sen.password_vault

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

// local_auth 要求 FragmentActivity，用 FlutterActivity 时生物识别一律失败
class MainActivity : FlutterFragmentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Android 13 起可以只禁止任务切换器的缩略图，不影响用户自己截屏
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            setRecentsScreenshotEnabled(false)
        }
    }

    // Android 12 及以下没有 setRecentsScreenshotEnabled：离开前台时临时加 FLAG_SECURE，
    // 任务切换器的缩略图就是黑的；回到前台再去掉，不影响用户自己截屏
    override fun onPause() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        }
        super.onPause()
    }

    override fun onResume() {
        super.onResume()
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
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
                "getAndroidPublicBackupDir" -> result.success(getPublicBackupDirPath())
                "writeAndroidPublicAutoBackup" -> {
                    val fileName = call.argument<String>("fileName")
                    val bytes = call.argument<ByteArray>("bytes")
                    val maxBackups = call.argument<Int>("maxBackups") ?: 5
                    if (fileName.isNullOrBlank() || bytes == null) {
                        result.error("invalid_args", "fileName/bytes 缺失", null)
                        return@setMethodCallHandler
                    }
                    try {
                        result.success(writeAndroidPublicAutoBackup(fileName, bytes, maxBackups))
                    } catch (e: Exception) {
                        result.error("write_failed", e.message, null)
                    }
                }

                else -> result.notImplemented()
            }
        }
    }

    private fun getPublicBackupDirPath(): String {
        val downloadsDir =
            Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS)
        return File(downloadsDir, PUBLIC_BACKUP_SUBDIR).absolutePath
    }

    private fun writeAndroidPublicAutoBackup(
        fileName: String,
        bytes: ByteArray,
        maxBackups: Int,
    ): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            writeViaMediaStore(fileName, bytes, maxBackups)
        } else {
            writeLegacyPublicFile(fileName, bytes, maxBackups)
        }
    }

    private fun writeViaMediaStore(
        fileName: String,
        bytes: ByteArray,
        maxBackups: Int,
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
            rotateMediaStoreBackups(maxBackups)
            return true
        } catch (e: Exception) {
            resolver.delete(uri, null, null)
            throw e
        }
    }

    private fun rotateMediaStoreBackups(maxBackups: Int) {
        val resolver = applicationContext.contentResolver
        val collection = MediaStore.Downloads.EXTERNAL_CONTENT_URI
        val projection = arrayOf(
            MediaStore.MediaColumns._ID,
            MediaStore.MediaColumns.DISPLAY_NAME,
        )
        val selection =
            "${MediaStore.MediaColumns.RELATIVE_PATH} LIKE ? AND ${MediaStore.MediaColumns.DISPLAY_NAME} LIKE ?"
        val selectionArgs = arrayOf("$PUBLIC_BACKUP_RELATIVE_PATH%", "pv_auto_%.pvbak")
        val idsToDelete = mutableListOf<Long>()

        resolver.query(
            collection,
            projection,
            selection,
            selectionArgs,
            "${MediaStore.MediaColumns.DISPLAY_NAME} ASC",
        )?.use { cursor ->
            while (cursor.moveToNext()) {
                idsToDelete.add(cursor.getLong(0))
            }
        }

        if (idsToDelete.size <= maxBackups) return
        val deleteCount = idsToDelete.size - maxBackups
        idsToDelete.take(deleteCount).forEach { id ->
            resolver.delete(ContentUris.withAppendedId(collection, id), null, null)
        }
    }

    private fun writeLegacyPublicFile(
        fileName: String,
        bytes: ByteArray,
        maxBackups: Int,
    ): Boolean {
        val directory = File(getPublicBackupDirPath())
        if (!directory.exists() && !directory.mkdirs()) {
            return false
        }

        // 原子写入：.tmp → flush/fsync → rename，避免进程被系统 kill
        // 时留下半写入的目标文件覆盖上一次有效备份。
        val targetFile = File(directory, fileName)
        val tmpFile = File(directory, "$fileName.tmp")
        try {
            java.io.FileOutputStream(tmpFile).use { fos ->
                fos.write(bytes)
                fos.flush()
                try {
                    fos.fd.sync()
                } catch (_: java.io.SyncFailedException) {
                    // 某些老设备 / 文件系统不支持 fsync，忽略
                }
            }
            if (targetFile.exists() && !targetFile.delete()) {
                tmpFile.delete()
                return false
            }
            if (!tmpFile.renameTo(targetFile)) {
                tmpFile.delete()
                return false
            }
        } catch (e: IOException) {
            if (tmpFile.exists()) tmpFile.delete()
            throw e
        }
        rotateLegacyBackups(directory, maxBackups)
        return true
    }

    private fun rotateLegacyBackups(directory: File, maxBackups: Int) {
        val backups = directory.listFiles()
            ?.filter { it.isFile && it.name.startsWith("pv_auto_") && it.name.endsWith(".pvbak") }
            ?.sortedBy { it.name }
            ?: return

        if (backups.size <= maxBackups) return
        backups.take(backups.size - maxBackups).forEach { it.delete() }
    }

    private companion object {
        const val PUBLIC_BACKUP_SUBDIR = "PasswordVault Backups"
        val PUBLIC_BACKUP_RELATIVE_PATH =
            "${Environment.DIRECTORY_DOWNLOADS}/$PUBLIC_BACKUP_SUBDIR"
    }
}
