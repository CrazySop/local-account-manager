package dev.local.account_manager

import android.content.ClipData
import android.content.ClipDescription
import android.content.ClipboardManager
import android.os.Build
import android.os.Bundle
import android.os.PersistableBundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.UUID

class MainActivity : FlutterActivity() {
    private val ownerKey = "dev.local.account_manager.clip"
    private var pendingClear: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "account_manager/secret_clipboard")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "copySensitive" -> {
                        val token = UUID.randomUUID().toString()
                        val clip = ClipData.newPlainText("", call.arguments as String)
                        clip.description.extras = PersistableBundle().apply {
                            // The constant's string value works on pre-33 keyboards too.
                            putBoolean(ClipDescription.EXTRA_IS_SENSITIVE, true)
                            putString(ownerKey, token)
                        }
                        try {
                            getSystemService(ClipboardManager::class.java).setPrimaryClip(clip)
                            pendingClear = null
                            result.success(token)
                        } catch (_: SecurityException) {
                            result.error("clipboard_denied", null, null)
                        }
                    }
                    "clearOwned" -> {
                        pendingClear = call.arguments as String
                        result.success(clearIfOwned())
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun clearIfOwned(): Boolean {
        val token = pendingClear ?: return true
        if (!hasWindowFocus()) return false
        return try {
            val clipboard = getSystemService(ClipboardManager::class.java)
            val description = clipboard.primaryClipDescription ?: return false
            if (description.extras?.getString(ownerKey) == token) {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                    clipboard.clearPrimaryClip()
                } else {
                    clipboard.setPrimaryClip(ClipData.newPlainText("", ""))
                }
            }
            pendingClear = null
            true
        } catch (_: SecurityException) {
            false
        }
    }

    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        if (hasFocus) clearIfOwned()
    }
}
