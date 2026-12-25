package com.ismail.mimo

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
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

        // Renk hex'ten Int'e çevir
        try {
            val color = android.graphics.Color.parseColor(paperColor)
            views.setInt(R.id.widget_background, "setBackgroundColor", color)
        } catch (_: Exception) {
            // Geçersiz renkse varsayılanı kullan
        }

        appWidgetManager.updateAppWidget(appWidgetId, views)
    }
}

