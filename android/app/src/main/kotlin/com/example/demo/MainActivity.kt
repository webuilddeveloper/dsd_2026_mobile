package td.webuild.dsd.ecert

import android.content.ClipData
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Bundle
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    companion object {
        private const val LINE_SHARE_CHANNEL = "td.webuild.dsd.ecert/line_share"
        private const val LINE_PACKAGE = "jp.naver.line.android"
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        //window.addFlags(WindowManager.LayoutParams.FLAG_SECURE) //ป้องกันแคป
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            LINE_SHARE_CHANNEL
        ).setMethodCallHandler { call, result ->
            if (call.method == "shareImageToLine") {
                val filePath = call.argument<String>("filePath")
                result.success(shareImageDirectlyToLine(filePath))
            } else {
                result.notImplemented()
            }
        }
    }

    private fun shareImageDirectlyToLine(filePath: String?): Boolean {
        if (filePath.isNullOrBlank()) return false
        return try {
            val file = File(filePath).canonicalFile
            val allowedDir = File(cacheDir, "ecard").canonicalFile
            if (!file.exists() || file.length() <= 0L ||
                !file.path.startsWith(allowedDir.path + File.separator)
            ) {
                return false
            }

            val uri = FileProvider.getUriForFile(
                this,
                "$packageName.ecard_fileprovider",
                file
            )

            // Send image-only payload: LINE rejects mixed image + text intents.
            val intent = Intent(Intent.ACTION_SEND).apply {
                type = "image/png"
                setPackage(LINE_PACKAGE)
                putExtra(Intent.EXTRA_STREAM, uri)
                clipData = ClipData.newUri(contentResolver, "DSD E-Card", uri)
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }

            val resolved = packageManager.queryIntentActivities(
                intent,
                PackageManager.MATCH_DEFAULT_ONLY
            )
            if (resolved.isEmpty()) {
                return false
            }

            grantUriPermission(
                LINE_PACKAGE,
                uri,
                Intent.FLAG_GRANT_READ_URI_PERMISSION
            )
            resolved.forEach { info ->
                grantUriPermission(
                    info.activityInfo.packageName,
                    uri,
                    Intent.FLAG_GRANT_READ_URI_PERMISSION
                )
            }

            startActivity(intent)
            true
        } catch (_: Exception) {
            false
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
    }
}
