package io.ente.photos

import android.app.Activity
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.provider.DocumentsContract
import io.ente.background.BackgroundManagerPlugin
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileDescriptor
import java.io.FileInputStream
import java.io.PrintWriter
import java.security.MessageDigest
import java.util.concurrent.Executors

class MainActivity : FlutterFragmentActivity() {
    companion object {
        private const val SAF_CHANNEL = "io.ente.photos/saf_export"
        private const val UPDATES_CHANNEL = "io.ente.photos/haoke_updates"
        private const val REQ_PICK_TREE = 41072
    }

    private val safExecutor = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())
    private var pendingTreeResult: MethodChannel.Result? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        BackgroundManagerPlugin.onForeground()
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SAF_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "pickDirectory" -> {
                        if (pendingTreeResult != null) {
                            result.error("BUSY", "Directory picker already active", null)
                            return@setMethodCallHandler
                        }
                        pendingTreeResult = result
                        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT_TREE).apply {
                            addFlags(
                                Intent.FLAG_GRANT_READ_URI_PERMISSION or
                                    Intent.FLAG_GRANT_WRITE_URI_PERMISSION or
                                    Intent.FLAG_GRANT_PREFIX_URI_PERMISSION
                            )
                        }
                        @Suppress("DEPRECATION")
                        startActivityForResult(intent, REQ_PICK_TREE)
                    }
                    "exportFile" -> {
                        val treeUriStr = call.argument<String>("treeUri")
                        val subDir = call.argument<String>("subDir") ?: ""
                        val displayName = call.argument<String>("displayName")
                        val mimeType = call.argument<String>("mimeType") ?: "application/octet-stream"
                        val sourcePath = call.argument<String>("sourcePath")
                        if (treeUriStr.isNullOrBlank() || displayName.isNullOrBlank() || sourcePath.isNullOrBlank()) {
                            result.error("INVALID_ARGS", "Missing export arguments", null)
                            return@setMethodCallHandler
                        }
                        safExecutor.execute {
                            val ok = copyToSafTree(Uri.parse(treeUriStr), subDir, displayName, mimeType, sourcePath)
                            mainHandler.post { result.success(ok) }
                        }
                    }
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, UPDATES_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getAppIdentity" -> result.success(readAppIdentity())
                    else -> result.notImplemented()
                }
            }
    }

    private fun readAppIdentity(): Map<String, Any>? {
        return try {
            val pm = applicationContext.packageManager
            val pkg = applicationContext.packageName
            val flags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                PackageManager.GET_SIGNING_CERTIFICATES
            } else {
                @Suppress("DEPRECATION")
                PackageManager.GET_SIGNATURES
            }
            @Suppress("DEPRECATION")
            val pi = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                pm.getPackageInfo(pkg, PackageManager.PackageInfoFlags.of(flags.toLong()))
            } else {
                pm.getPackageInfo(pkg, flags)
            }
            val vc = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                pi.longVersionCode
            } else {
                @Suppress("DEPRECATION")
                pi.versionCode.toLong()
            }
            val certBytes = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                val info = pi.signingInfo
                when {
                    info == null -> null
                    info.hasMultipleSigners() -> info.apkContentsSigners?.firstOrNull()?.toByteArray()
                    else -> info.signingCertificateHistory?.firstOrNull()?.toByteArray()
                }
            } else {
                @Suppress("DEPRECATION")
                pi.signatures?.firstOrNull()?.toByteArray()
            } ?: return null
            val digest = MessageDigest.getInstance("SHA-256").digest(certBytes)
            val hex = digest.joinToString("") { "%02x".format(it) }
            mapOf(
                "packageName" to pkg,
                "versionCode" to vc.toInt(),
                "certificateSha256" to hex,
                "sdkInt" to Build.VERSION.SDK_INT,
                "supportedAbis" to Build.SUPPORTED_ABIS.toList(),
            )
        } catch (_: Exception) {
            null
        }
    }

    @Suppress("DEPRECATION")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode == REQ_PICK_TREE) {
            val cb = pendingTreeResult
            pendingTreeResult = null
            if (cb != null) {
                val uri = if (resultCode == Activity.RESULT_OK) data?.data else null
                cb.success(uri?.toString())
            }
            return
        }
        super.onActivityResult(requestCode, resultCode, data)
    }

    private fun copyToSafTree(
        treeUri: Uri,
        subDir: String,
        displayName: String,
        mimeType: String,
        sourcePath: String,
    ): Boolean {
        return try {
            val source = File(sourcePath)
            if (!source.exists() || !source.isFile) return false
            val resolver = applicationContext.contentResolver
            val rootDocId = DocumentsContract.getTreeDocumentId(treeUri)
            var parentDocUri = DocumentsContract.buildDocumentUriUsingTree(treeUri, rootDocId)
            val safeSub = subDir.replace(Regex("[\\\\/:*?\"<>|\\x00-\\x1f]"), "_").trim()
            if (safeSub.isNotEmpty() && safeSub != "." && safeSub != "..") {
                parentDocUri = findOrCreateSubDir(treeUri, rootDocId, safeSub) ?: return false
            }
            val safeName = displayName.replace(Regex("[\\\\/:*?\"<>|\\x00-\\x1f]"), "_").trim()
                .ifEmpty { "media" }
            val destUri = DocumentsContract.createDocument(resolver, parentDocUri, mimeType, safeName)
                ?: return false
            resolver.openOutputStream(destUri, "w")?.use { out ->
                FileInputStream(source).use { input ->
                    input.copyTo(out, bufferSize = 64 * 1024)
                }
                true
            } ?: false
        } catch (_: Exception) {
            false
        }
    }

    private fun findOrCreateSubDir(treeUri: Uri, parentDocId: String, name: String): Uri? {
        val resolver = applicationContext.contentResolver
        val childrenUri = DocumentsContract.buildChildDocumentsUriUsingTree(treeUri, parentDocId)
        val projection = arrayOf(
            DocumentsContract.Document.COLUMN_DOCUMENT_ID,
            DocumentsContract.Document.COLUMN_DISPLAY_NAME,
            DocumentsContract.Document.COLUMN_MIME_TYPE,
        )
        resolver.query(childrenUri, projection, null, null, null)?.use { cursor ->
            while (cursor.moveToNext()) {
                val id = cursor.getString(0)
                val childName = cursor.getString(1)
                val mime = cursor.getString(2)
                if (childName == name && mime == DocumentsContract.Document.MIME_TYPE_DIR) {
                    return DocumentsContract.buildDocumentUriUsingTree(treeUri, id)
                }
            }
        }
        val parentUri = DocumentsContract.buildDocumentUriUsingTree(treeUri, parentDocId)
        return DocumentsContract.createDocument(
            resolver,
            parentUri,
            DocumentsContract.Document.MIME_TYPE_DIR,
            name,
        )
    }

    override fun onDestroy() {
        safExecutor.shutdown()
        super.onDestroy()
    }

    override fun onNewIntent(intent: Intent) {
        setIntent(intent)
        super.onNewIntent(intent)
    }

    override fun shouldHandleDeeplinking(): Boolean = false

    override fun dump(
        prefix: String,
        fd: FileDescriptor?,
        writer: PrintWriter,
        args: Array<out String>?,
    ) {
        if (args?.singleOrNull() == "--ente-logs") {
            AdbDiagnostics.dumpLogs(this, writer)
        } else {
            super.dump(prefix, fd, writer, args)
        }
    }
}
