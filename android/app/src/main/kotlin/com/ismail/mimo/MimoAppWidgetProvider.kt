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
open class MimoAppWidgetProvider : AppWidgetProvider() {

    protected open val widgetLayoutRes: Int
        get() = R.layout.widget_layout

    companion object {
        const val PREFS_NAME = "mimo_widget_prefs"
        const val KEY_SENDER = "widget_sender_nickname"
        const val KEY_NOTE = "widget_note_content"
        const val KEY_IMAGE = "widget_image_url"
        const val KEY_PAPER = "widget_paper_color"
        const val KEY_CREATED = "widget_created_at"

        fun notifyWidgetUpdate(context: Context) {
            val appWidgetManager = AppWidgetManager.getInstance(context)
            val providers = listOf(
                Mimo1x1AppWidgetProvider::class.java to Mimo1x1AppWidgetProvider(),
                MimoSmallAppWidgetProvider::class.java to MimoSmallAppWidgetProvider(),
                MimoSquareAppWidgetProvider::class.java to MimoSquareAppWidgetProvider(),
                Mimo3x1AppWidgetProvider::class.java to Mimo3x1AppWidgetProvider(),
                Mimo2x4AppWidgetProvider::class.java to Mimo2x4AppWidgetProvider(),
                Mimo2x5AppWidgetProvider::class.java to Mimo2x5AppWidgetProvider(),
                Mimo3x2AppWidgetProvider::class.java to Mimo3x2AppWidgetProvider(),
            )
            for ((providerClass, provider) in providers) {
                val componentName = ComponentName(context, providerClass)
                val appWidgetIds = appWidgetManager.getAppWidgetIds(componentName)
                if (appWidgetIds.isNotEmpty()) {
                    provider.onUpdate(context, appWidgetManager, appWidgetIds)
                }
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
        val parsedPaperColor = runCatching {
            android.graphics.Color.parseColor(paperColor)
        }.getOrDefault(android.graphics.Color.rgb(254, 251, 244))
        val darkPaper = android.graphics.Color.luminance(parsedPaperColor) < 0.42f
        val textColor = if (darkPaper) {
            android.graphics.Color.WHITE
        } else {
            android.graphics.Color.rgb(53, 48, 57)
        }
        val views = RemoteViews(context.packageName, widgetLayoutRes)
        views.setTextViewText(R.id.widget_sender, senderNickname)
        views.setTextViewText(R.id.widget_note, noteContent)
        views.setTextColor(R.id.widget_sender, textColor)
        views.setInt(R.id.widget_background, "setBackgroundColor", parsedPaperColor)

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
                        BitmapFactory.Options().apply { inSampleSize = 1 },
                    )
                    }
                }.getOrNull()
                if (bitmap != null) {
                    Handler(Looper.getMainLooper()).post {
                        val imageViews = RemoteViews(context.packageName, widgetLayoutRes)
                        imageViews.setTextViewText(R.id.widget_sender, senderNickname)
                        imageViews.setTextViewText(R.id.widget_note, noteContent)
                        imageViews.setTextColor(R.id.widget_sender, textColor)
                        imageViews.setViewVisibility(R.id.widget_image, android.view.View.VISIBLE)
                        imageViews.setImageViewBitmap(R.id.widget_image, bitmap)
                        imageViews.setInt(
                            R.id.widget_background,
                            "setBackgroundColor",
                            parsedPaperColor,
                        )
                        appWidgetManager.updateAppWidget(appWidgetId, imageViews)
                    }
                }
            }.start()
        }

    }
}

class MimoSmallAppWidgetProvider : MimoAppWidgetProvider() {
    override val widgetLayoutRes: Int
        get() = R.layout.widget_layout_2x1
}

class MimoSquareAppWidgetProvider : MimoAppWidgetProvider()

class Mimo3x1AppWidgetProvider : MimoAppWidgetProvider() {
    override val widgetLayoutRes: Int
        get() = R.layout.widget_layout_3x1
}

class Mimo1x1AppWidgetProvider : MimoAppWidgetProvider() {
    override val widgetLayoutRes: Int
        get() = R.layout.widget_layout_1x1
}

class Mimo2x4AppWidgetProvider : MimoAppWidgetProvider() {
    override val widgetLayoutRes: Int
        get() = R.layout.widget_layout_2x4
}

class Mimo2x5AppWidgetProvider : MimoAppWidgetProvider() {
    override val widgetLayoutRes: Int
        get() = R.layout.widget_layout_2x5
}

class Mimo3x2AppWidgetProvider : MimoAppWidgetProvider() {
    override val widgetLayoutRes: Int
        get() = R.layout.widget_layout_3x2
}


