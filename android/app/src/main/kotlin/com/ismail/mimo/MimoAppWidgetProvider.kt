package com.ismail.mimo

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.SharedPreferences
import android.graphics.BitmapFactory
import android.os.Handler
import android.os.Looper
import android.widget.RemoteViews
import java.net.URL
import com.ismail.mimo.R

/**
 * Android ana ekran widget'ı.
 * Flutter'dan MethodChannel üzerinden gelen veriyi SharedPreferences'tan okur
 * ve RemoteViews ile widget arayüzünü günceller.
 */
class MimoAppWidgetProvider : AppWidgetProvider() {

    companion object {
        const val PREFS_NAME = "mimo_widget_prefs"
        const val KEY_SENDER = "widget_sender_nickname"
        const val KEY_NOTE = "widget_note_content"
        const val KEY_IMAGE = "widget_image_url"
        const val KEY_PAPER = "widget_paper_color"
        const val KEY_CREATED = "widget_created_at"

        fun notifyWidgetUpdate(context: Context) {
            val appWidgetManager = AppWidgetManager.getInstance(context)
            val componentName = ComponentName(context, MimoAppWidgetProvider::class.java)
            val appWidgetIds = appWidgetManager.getAppWidgetIds(componentName)
            if (appWidgetIds.isNotEmpty()) {
                val instance = MimoAppWidgetProvider()
                instance.onUpdate(context, appWidgetManager, appWidgetIds)
            }
        }
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateAppWidget(context, appWidgetManager, appWidgetId)
        }
    }

    override fun onEnabled(context: Context) {
        // Widget ilk kez eklendiğinde
    }

    override fun onDisabled(context: Context) {
        // Widget kaldırıldığında
    }

    private fun updateAppWidget(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int
    ) {
        val prefs: SharedPreferences = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val senderNickname = prefs.getString(KEY_SENDER, "Arkadaşın") ?: "Arkadaşın"
        val noteContent = prefs.getString(KEY_NOTE, "Güzel bir günler dilerim ❤️") ?: "Güzel bir günler dilerim ❤️"
        val paperColor = prefs.getString(KEY_PAPER, "#FFF8F0") ?: "#FFF8F0"

        val views = RemoteViews(context.packageName, R.layout.widget_layout)
        views.setTextViewText(R.id.widget_sender, senderNickname)
        views.setTextViewText(R.id.widget_note, noteContent)
        try {
            views.setInt(
                R.id.widget_background,
                "setBackgroundColor",
                android.graphics.Color.parseColor(paperColor),
            )
        } catch (_: Exception) {
            // Keep the layout's default paper color.
        }

        val imageUrl = prefs.getString(KEY_IMAGE, null)
        if (imageUrl.isNullOrBlank()) {
            views.setViewVisibility(R.id.widget_image, android.view.View.GONE)
            appWidgetManager.updateAppWidget(appWidgetId, views)
        } else {
            views.setViewVisibility(R.id.widget_image, android.view.View.GONE)
            appWidgetManager.updateAppWidget(appWidgetId, views)
            Thread {
                val bitmap = runCatching {
                    val connection = URL(imageUrl).openConnection().apply {
                        connectTimeout = 8000
                        readTimeout = 8000
                    }
                    connection.getInputStream().use { input ->
                    BitmapFactory.decodeStream(
                        input,
                        null,
                        BitmapFactory.Options().apply { inSampleSize = 4 },
                    )
                    }
                }.getOrNull()
                if (bitmap != null) {
                    Handler(Looper.getMainLooper()).post {
                        val imageViews = RemoteViews(context.packageName, R.layout.widget_layout)
                        imageViews.setTextViewText(R.id.widget_sender, senderNickname)
                        imageViews.setTextViewText(R.id.widget_note, noteContent)
                        imageViews.setViewVisibility(R.id.widget_image, android.view.View.VISIBLE)
                        imageViews.setImageViewBitmap(R.id.widget_image, bitmap)
                        imageViews.setInt(
                            R.id.widget_background,
                            "setBackgroundColor",
                            android.graphics.Color.parseColor(paperColor),
                        )
                        appWidgetManager.updateAppWidget(appWidgetId, imageViews)
                    }
                }
            }.start()
        }

    }
}

