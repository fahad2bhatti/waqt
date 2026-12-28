package com.fahadapps.waqt

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

/** Home screen widget. Redrawn whenever the alarms are set, so also at every Azan. */
class PrayerWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) =
        update(context)

    private class Cell(val prayer: String, val box: Int, val name: Int, val time: Int)

    companion object {
        private const val DARK = 0xFF0E1512.toInt()
        private const val LIGHT = 0xFFF2EFE6.toInt()
        private const val MUTED = 0xFF8FA398.toInt()

        private val cells = listOf(
            Cell("Fajr", R.id.widget_fajr, R.id.widget_fajr_name, R.id.widget_fajr_time),
            Cell("Dhuhr", R.id.widget_dhuhr, R.id.widget_dhuhr_name, R.id.widget_dhuhr_time),
            Cell("Asr", R.id.widget_asr, R.id.widget_asr_name, R.id.widget_asr_time),
            Cell("Maghrib", R.id.widget_maghrib, R.id.widget_maghrib_name, R.id.widget_maghrib_time),
            Cell("Isha", R.id.widget_isha, R.id.widget_isha_name, R.id.widget_isha_time),
        )

        fun update(context: Context) {
            val manager = AppWidgetManager.getInstance(context) ?: return
            val widget = ComponentName(context, PrayerWidget::class.java)
            if (manager.getAppWidgetIds(widget).isNotEmpty()) {
                manager.updateAppWidget(widget, views(context))
            }
        }

        /** Asks the launcher to add the widget. False when it cannot. */
        fun requestPin(context: Context): Boolean {
            if (Build.VERSION.SDK_INT < 26) return false
            val manager = AppWidgetManager.getInstance(context) ?: return false
            if (!manager.isRequestPinAppWidgetSupported) return false
            val extras = Bundle().apply {
                putParcelable(AppWidgetManager.EXTRA_APPWIDGET_PREVIEW, views(context))
            }
            return manager.requestPinAppWidget(
                ComponentName(context, PrayerWidget::class.java), extras, null,
            )
        }

        private fun title(name: String) = if (name == "jummah") "Jummah" else name

        private fun views(context: Context): RemoteViews {
            val views = RemoteViews(context.packageName, R.layout.widget_prayer)
            views.setOnClickPendingIntent(
                android.R.id.background,
                PendingIntent.getActivity(
                    context,
                    0,
                    Intent(context, MainActivity::class.java),
                    PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
                ),
            )

            val now = System.currentTimeMillis()
            val prayers = AlarmScheduler.load(context)
                .filter { it.name !in AlarmScheduler.RAMADAN_ALARMS }
            val next = prayers.filter { it.millis > now }.minByOrNull { it.millis }
            // After Isha this is already tomorrow.
            val day = next?.let { format("yyyyMMdd", it.millis) }
            val shown = prayers.filter { format("yyyyMMdd", it.millis) == day }

            views.setTextViewText(R.id.widget_label, if (next == null) "Prayer times" else "Next prayer")
            views.setTextViewText(R.id.widget_name, next?.let { title(it.name) } ?: "Open Waqt")
            views.setTextViewText(R.id.widget_time, next?.let { format("h:mm a", it.millis) } ?: "")
            views.setViewVisibility(R.id.widget_left, if (next == null) View.GONE else View.VISIBLE)
            if (next != null) {
                views.setChronometerCountDown(R.id.widget_left, true)
                views.setChronometer(
                    R.id.widget_left,
                    SystemClock.elapsedRealtime() + next.millis - now,
                    "in %s",
                    true,
                )
            }

            for (cell in cells) {
                val slot = shown.firstOrNull {
                    it.name == cell.prayer || cell.prayer == "Dhuhr" && it.name == "jummah"
                }
                val isNext = slot != null && slot == next
                views.setTextViewText(cell.name, slot?.let { title(it.name) } ?: cell.prayer)
                views.setTextViewText(cell.time, slot?.let { format("h:mm", it.millis) } ?: "--:--")
                views.setInt(cell.box, "setBackgroundResource", if (isNext) R.drawable.widget_next else 0)
                views.setTextColor(cell.name, if (isNext) DARK else MUTED)
                views.setTextColor(cell.time, if (isNext) DARK else LIGHT)
            }
            return views
        }

        private fun format(pattern: String, millis: Long) =
            SimpleDateFormat(pattern, Locale.ENGLISH).format(Date(millis))
    }
}
