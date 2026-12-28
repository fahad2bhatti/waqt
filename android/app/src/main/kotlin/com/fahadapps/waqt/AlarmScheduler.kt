package com.fahadapps.waqt

import android.Manifest
import android.app.AlarmManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Notification
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import org.json.JSONArray
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

data class AzanSlot(val name: String, val millis: Long)

object AlarmScheduler {
    private const val PREFS = "waqt_azan"
    private const val KEY_SLOTS = "slots"
    private const val KEY_PENDING_PRAYED = "pending_prayed"
    private const val MAX_SLOTS = 200 // older versions armed up to this many
    private const val ARMED_SLOTS = 50 // the next ones; each Azan arms more from storage
    private const val TEST_REQUEST_CODE = MAX_SLOTS
    private const val SNOOZE_REQUEST_CODE = MAX_SLOTS + 1
    private const val RAMADAN_CHANNEL_ID = "ramadan"
    private const val GOLD = 0xFFD9B26B // AppColors.gold

    const val CHANNEL_ID = "azan"
    const val SEHRI = "Sehri"
    const val IFTAR = "Iftar"
    const val RAMADAN = "Ramadan"
    val RAMADAN_ALARMS = setOf(SEHRI, IFTAR, RAMADAN)
    const val EXTRA_CALENDAR = "open_calendar"
    const val ACTION_AZAN = "com.fahadapps.waqt.AZAN"
    const val ACTION_PRAYED = "com.fahadapps.waqt.PRAYED"
    const val ACTION_DISMISS = "com.fahadapps.waqt.DISMISS"

    @Synchronized
    fun schedule(context: Context, slots: List<AzanSlot>) {
        cancelAll(context)
        if (slots.none { it.name == SEHRI }) cancel(context, SNOOZE_REQUEST_CODE)
        save(context, slots)
        arm(context, slots)
        PrayerWidget.update(context)
    }

    fun scheduleTestAlarm(context: Context, seconds: Int) =
        armOne(context, TEST_REQUEST_CODE, AzanSlot("Test", System.currentTimeMillis() + seconds * 1000L))

    /** Rings Sehri again, unless the fast would have begun by then. */
    fun snoozeSehri(context: Context, minutes: Int) {
        val now = System.currentTimeMillis()
        val at = now + minutes * 60_000L
        val fajr = ReminderScheduler.nextSlotMillis(context, now)
        if (fajr == null || at < fajr) armOne(context, SNOOZE_REQUEST_CODE, AzanSlot(SEHRI, at))
    }

    private fun armOne(context: Context, requestCode: Int, slot: AzanSlot) {
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val showIntent = PendingIntent.getActivity(
            context,
            0,
            Intent(context, MainActivity::class.java),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        setAlarm(context, alarmManager, slot.millis, showIntent, pendingFor(context, requestCode, slot))
    }

    /** Clears first: request codes shift as slots pass, and a stale one would ring twice. */
    @Synchronized
    fun rescheduleFromStorage(context: Context) {
        cancelAll(context)
        arm(context, load(context))
        PrayerWidget.update(context)
    }

    private fun arm(context: Context, slots: List<AzanSlot>) {
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val now = System.currentTimeMillis()
        val showIntent = PendingIntent.getActivity(
            context,
            0,
            Intent(context, MainActivity::class.java),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        slots
            .filter { it.millis > now }
            .sortedBy { it.millis }
            .take(ARMED_SLOTS)
            .forEachIndexed { index, slot ->
                setAlarm(context, alarmManager, slot.millis, showIntent, pendingFor(context, index, slot))
            }
    }

    /** Without the exact alarm permission setAlarmClock throws, so use one that Android may delay (up to an hour). */
    fun setAlarm(
        context: Context,
        alarmManager: AlarmManager,
        millis: Long,
        show: PendingIntent,
        pending: PendingIntent,
    ) {
        if (DeviceHealth.exactAlarmsAllowed(context)) {
            alarmManager.setAlarmClock(AlarmManager.AlarmClockInfo(millis, show), pending)
        } else {
            alarmManager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, millis, pending)
        }
    }

    private fun cancelAll(context: Context) {
        for (index in 0..TEST_REQUEST_CODE) cancel(context, index)
    }

    private fun cancel(context: Context, requestCode: Int) {
        val pending = pendingFor(context, requestCode, AzanSlot("", 0L))
        (context.getSystemService(Context.ALARM_SERVICE) as AlarmManager).cancel(pending)
        pending.cancel()
    }

    @Synchronized
    fun clear(context: Context) {
        cancelAll(context)
        cancel(context, SNOOZE_REQUEST_CODE)
        ReminderScheduler.cancelAll(context)
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().clear().apply()
        PrayerWidget.update(context)
    }

    private fun pendingFor(context: Context, requestCode: Int, slot: AzanSlot): PendingIntent {
        val intent = Intent(context, AzanReceiver::class.java).apply {
            action = ACTION_AZAN
            putExtra("name", slot.name)
            putExtra("millis", slot.millis)
        }
        return PendingIntent.getBroadcast(
            context,
            requestCode,
            intent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
    }

    private fun save(context: Context, slots: List<AzanSlot>) {
        val array = JSONArray()
        slots.forEach {
            array.put(JSONObject().put("name", it.name).put("millis", it.millis))
        }
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit().putString(KEY_SLOTS, array.toString()).apply()
    }

    fun load(context: Context): List<AzanSlot> {
        val raw = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getString(KEY_SLOTS, null) ?: return emptyList()
        val array = JSONArray(raw)
        return (0 until array.length()).map {
            val item = array.getJSONObject(it)
            AzanSlot(item.getString("name"), item.getLong("millis"))
        }
    }

    // "I prayed" taps from the notification, handed to Flutter on next resume.

    fun addPendingPrayed(context: Context, key: String) {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val updated = (prefs.getStringSet(KEY_PENDING_PRAYED, emptySet()) ?: emptySet()) + key
        prefs.edit().putStringSet(KEY_PENDING_PRAYED, updated).apply()
    }

    fun takePendingPrayed(context: Context): List<String> {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val keys = prefs.getStringSet(KEY_PENDING_PRAYED, emptySet())?.toList() ?: emptyList()
        prefs.edit().remove(KEY_PENDING_PRAYED).apply()
        return keys
    }

    // Notification (matches the Figma Azan screen)

    fun showAzanNotification(context: Context, name: String, millis: Long) {
        if (Build.VERSION.SDK_INT >= 33 &&
            ContextCompat.checkSelfPermission(context, Manifest.permission.POST_NOTIFICATIONS)
            != PackageManager.PERMISSION_GRANTED
        ) return

        ensureChannel(context)
        val id = name.hashCode()
        val time = SimpleDateFormat("h:mm a", Locale.ENGLISH).format(Date(millis))
        val dayKey = SimpleDateFormat("yyyy-MM-dd", Locale.ENGLISH).format(Date(millis))

        val open = PendingIntent.getActivity(
            context,
            1,
            Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            },
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        val logName = if (name == "jummah") "Dhuhr" else name
        val prayed = actionIntent(context, id, ACTION_PRAYED, "$dayKey|$logName")
        val dismiss = actionIntent(context, id + 1, ACTION_DISMISS, null, id)

        val notification = NotificationCompat.Builder(context, CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_stat_waqt)
            .setColor(GOLD.toInt())
            .setContentTitle("${name.uppercase(Locale.ENGLISH)}  $time")
            .setContentText("Time for Azan")
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setCategory(NotificationCompat.CATEGORY_ALARM)
            .setFullScreenIntent(open, true)
            .setAutoCancel(true)
            .setContentIntent(open)
            .addAction(0, "I prayed", prayed)
            .addAction(0, "Dismiss", dismiss)
            .build()
        NotificationManagerCompat.from(context).notify(id, notification)
    }

    /** The Ramadan eve and Iftar reminders, and Sehri when its alarm service could not start. */
    fun showRamadanNotification(context: Context, name: String) {
        if (Build.VERSION.SDK_INT >= 33 &&
            ContextCompat.checkSelfPermission(context, Manifest.permission.POST_NOTIFICATIONS)
            != PackageManager.PERMISSION_GRANTED
        ) return

        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= 26) {
            manager.createNotificationChannel(
                NotificationChannel(
                    RAMADAN_CHANNEL_ID, "Ramadan reminders", NotificationManager.IMPORTANCE_HIGH,
                ),
            )
        }
        val now = System.currentTimeMillis()
        val end = ReminderScheduler.nextSlotMillis(context, now)
        val time = end?.let { SimpleDateFormat("h:mm a", Locale.ENGLISH).format(Date(it)) }
        val builder = NotificationCompat.Builder(context, RAMADAN_CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_stat_waqt)
            .setColor(GOLD.toInt())
            .setContentTitle(
                when (name) {
                    SEHRI -> "Time for Sehri"
                    IFTAR -> "Get ready for Iftar"
                    else -> "Ramadan is about to begin"
                },
            )
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setCategory(NotificationCompat.CATEGORY_REMINDER)
            .setAutoCancel(true)
            .setContentIntent(
                PendingIntent.getActivity(
                    context,
                    2,
                    Intent(context, MainActivity::class.java)
                        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
                        .putExtra(EXTRA_CALENDAR, true),
                    PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
                ),
            )
        if (name == RAMADAN) {
            builder.setContentText("Turn on your Sehri and Iftar alarms")
        } else if (end != null) {
            builder.setContentText(if (name == SEHRI) "Sehri ends at $time" else "Iftar at $time")
                .setTimeoutAfter(end - now)
        }
        manager.notify(name.hashCode(), builder.build())
    }

    private fun actionIntent(
        context: Context,
        requestCode: Int,
        action: String,
        logKey: String?,
        notificationId: Int = requestCode,
    ): PendingIntent {
        val intent = Intent(context, AzanActionReceiver::class.java).apply {
            this.action = action
            putExtra("nid", notificationId)
            if (logKey != null) putExtra("logKey", logKey)
        }
        return PendingIntent.getBroadcast(
            context,
            requestCode,
            intent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
    }

    private fun ensureChannel(context: Context) {
        if (Build.VERSION.SDK_INT < 26) return
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (manager.getNotificationChannel(CHANNEL_ID) != null) return
        manager.createNotificationChannel(
            NotificationChannel(CHANNEL_ID, "Azan", NotificationManager.IMPORTANCE_HIGH).apply {
                description = "Prayer time alerts"
                setBypassDnd(true)
                lockscreenVisibility = Notification.VISIBILITY_PUBLIC
            },
        )
    }
}
