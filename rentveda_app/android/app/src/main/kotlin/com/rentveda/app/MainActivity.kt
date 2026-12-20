package com.rentveda.app

import android.content.ClipData
import android.content.ContentValues
import android.content.Intent
import android.content.pm.PackageManager
import android.media.MediaScannerConnection
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.rentveda.app/file_downloader"
    private val WHATSAPP_CHANNEL = "com.rentveda.app/whatsapp_share"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "saveToDownloads") {
                val bytes = call.argument<ByteArray>("bytes")
                val filePath = call.argument<String>("filePath")
                val fileName = call.argument<String>("fileName") ?: "downloaded_file"
                val mimeType = call.argument<String>("mimeType") ?: "application/octet-stream"

                try {
                    val finalBytes = bytes ?: if (filePath != null) {
                        File(filePath).readBytes()
                    } else {
                        null
                    }

                    if (finalBytes == null) {
                        result.error("INVALID_ARGS", "Either bytes or filePath must be provided", null)
                        return@setMethodCallHandler
                    }

                    val savedPath = saveToPublicDownloads(fileName, mimeType, finalBytes)
                    result.success(savedPath)
                } catch (e: Exception) {
                    result.error("SAVE_FAILED", e.message, null)
                }
            } else {
                result.notImplemented()
            }
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, WHATSAPP_CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "shareImageToWhatsApp") {
                val filePath = call.argument<String>("filePath")
                val text = call.argument<String>("text")
                val phone = call.argument<String>("phone")

                if (filePath.isNullOrBlank()) {
                    result.error("INVALID_ARGS", "filePath is required", null)
                    return@setMethodCallHandler
                }

                try {
                    shareImageToWhatsApp(filePath, text, phone)
                    result.success(true)
                } catch (e: WhatsAppNotInstalledException) {
                    result.error("WHATSAPP_NOT_INSTALLED", e.message, null)
                } catch (e: Exception) {
                    result.error("WHATSAPP_SHARE_FAILED", e.message, null)
                }
            } else {
                result.notImplemented()
            }
        }
    }

    private class WhatsAppNotInstalledException : Exception("WhatsApp is not installed on this device")

    private fun isPackageInstalled(pkgName: String): Boolean {
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                packageManager.getPackageInfo(pkgName, PackageManager.PackageInfoFlags.of(0))
            } else {
                @Suppress("DEPRECATION")
                packageManager.getPackageInfo(pkgName, 0)
            }
            true
        } catch (_: PackageManager.NameNotFoundException) {
            false
        }
    }

    private fun buildWhatsAppImageIntent(
        targetPackage: String,
        uri: Uri,
        text: String?,
        phone: String?,
    ): Intent {
        grantUriPermission(targetPackage, uri, Intent.FLAG_GRANT_READ_URI_PERMISSION)
        return Intent(Intent.ACTION_SEND).apply {
            type = "image/png"
            setPackage(targetPackage)
            putExtra(Intent.EXTRA_STREAM, uri)
            if (!text.isNullOrBlank()) {
                putExtra(Intent.EXTRA_TEXT, text)
            }
            if (!phone.isNullOrBlank()) {
                putExtra("jid", "$phone@s.whatsapp.net")
            }
            clipData = ClipData.newUri(contentResolver, "Invoice", uri)
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        }
    }

    private fun shareImageToWhatsApp(filePath: String, text: String?, phone: String?) {
        val sourceFile = File(filePath)
        if (!sourceFile.exists()) {
            throw Exception("Invoice image file not found")
        }

        val installedPackages = listOf("com.whatsapp", "com.whatsapp.w4b").filter { isPackageInstalled(it) }
        if (installedPackages.isEmpty()) {
            throw WhatsAppNotInstalledException()
        }

        val shareDir = File(cacheDir, "shared_invoices")
        if (!shareDir.exists()) {
            shareDir.mkdirs()
        } else {
            val cutoff = System.currentTimeMillis() - 60 * 60 * 1000L
            shareDir.listFiles()?.forEach { file ->
                if (file.lastModified() < cutoff) {
                    file.delete()
                }
            }
        }

        val safeName = sourceFile.name.ifBlank { "invoice.png" }
        val cachedFile = File(shareDir, safeName)
        sourceFile.copyTo(cachedFile, overwrite = true)

        val authority = "${applicationContext.packageName}.rentveda.fileprovider"
        val uri = FileProvider.getUriForFile(this, authority, cachedFile)

        // Launch directly with target package so custom extras like `jid` are preserved.
        var lastError: Exception? = null
        for (pkg in installedPackages) {
            try {
                startActivity(buildWhatsAppImageIntent(pkg, uri, text, phone))
                return
            } catch (e: Exception) {
                lastError = e
            }
        }
        throw lastError ?: WhatsAppNotInstalledException()
    }

    private fun saveToPublicDownloads(fileName: String, mimeType: String, bytes: ByteArray): String {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val values = ContentValues().apply {
                put(MediaStore.Downloads.DISPLAY_NAME, fileName)
                put(MediaStore.Downloads.MIME_TYPE, mimeType)
                put(MediaStore.Downloads.RELATIVE_PATH, Environment.DIRECTORY_DOWNLOADS)
                put(MediaStore.Downloads.IS_PENDING, 1)
            }

            val resolver = contentResolver
            val uri = resolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values)
                ?: throw Exception("Failed to create MediaStore entry for Downloads")

            resolver.openOutputStream(uri)?.use { outputStream ->
                outputStream.write(bytes)
                outputStream.flush()
            } ?: throw Exception("Failed to open output stream for Downloads")

            values.clear()
            values.put(MediaStore.Downloads.IS_PENDING, 0)
            resolver.update(uri, values, null, null)

            return "Downloads/$fileName"
        } else {
            val downloadsDir = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS)
            if (!downloadsDir.exists()) {
                downloadsDir.mkdirs()
            }
            val targetFile = File(downloadsDir, fileName)
            FileOutputStream(targetFile).use { outputStream ->
                outputStream.write(bytes)
                outputStream.flush()
            }
            MediaScannerConnection.scanFile(this, arrayOf(targetFile.absolutePath), arrayOf(mimeType), null)
            return targetFile.absolutePath
        }
    }
}
