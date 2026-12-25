package com.ismail.mimo

import android.content.Context
import android.content.SharedPreferences
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

  companion object {
    private const val CHANNEL = "com.ismail.mimo/widget"
    private const val PREFS_NAME = "mimo_widget_prefs"
  }

  override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)

    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
      when (call.method) {
        "saveWidgetData" -> {
          val args = call.arguments as? Map<String, Any> ?: run {
            result.error("INVALID_ARGS", "Expected dictionary", null)
            return@setMethodCallHandler
          }
          val prefs: SharedPreferences = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
          val edit = prefs.edit()
          edit.putString("widget_sender_nickname", args["senderNickname"] as? String)
          edit.putString("widget_note_content", args["notePreview"] as? String)
          edit.putString("widget_image_url", args["imageUrl"] as? String)
          edit.putString("widget_paper_color", args["paperColor"] as? String)
          edit.putString("widget_created_at", args["createdAt"] as? String)
          edit.apply()
          MimoAppWidgetProvider.notifyWidgetUpdate(this@MainActivity)
          result.success(null)
        }
        "refreshWidget" -> {
          MimoAppWidgetProvider.notifyWidgetUpdate(this@MainActivity)
          result.success(null)
        }
        else -> result.notImplemented()
      }
    }
  }

  override fun onCreate(savedInstanceState: Bundle?) {
    super.onCreate(savedInstanceState)
  }
}
