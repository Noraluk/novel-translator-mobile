package com.example.novel_translator_mobile

import android.content.ClipData
import android.content.ClipDescription
import android.content.ClipboardManager
import android.content.Context
import android.os.Build
import android.os.PersistableBundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val clipboardChannel = "novel_translator_mobile/clipboard"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, clipboardChannel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "setText" -> {
                        val text = call.argument<String>("text").orEmpty()
                        val label = call.argument<String>("label") ?: "Novel chapter"
                        val sensitive = call.argument<Boolean>("sensitive") ?: true
                        setClipboardText(text, label, sensitive)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun setClipboardText(text: String, label: String, sensitive: Boolean) {
        val clipboard = getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
        val clip = ClipData.newPlainText(label, text)
        if (sensitive) {
            val key = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                ClipDescription.EXTRA_IS_SENSITIVE
            } else {
                "android.content.extra.IS_SENSITIVE"
            }
            clip.description.extras = PersistableBundle().apply {
                putBoolean(key, true)
            }
        }
        clipboard.setPrimaryClip(clip)
    }
}
