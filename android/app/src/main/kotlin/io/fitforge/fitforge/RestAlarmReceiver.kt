package io.fitforge.fitforge

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.graphics.BitmapFactory
import android.graphics.Color
import android.media.AudioAttributes
import android.net.Uri
import android.os.Build
import androidx.core.app.NotificationCompat

/**
 * Muestra el fin del descanso aunque el proceso de Flutter esté congelado.
 * Samsung aplaza las alarmas inexactas del plugin; esta la dispara AlarmManager.
 */
class RestAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val id = intent.getIntExtra(RestAlarmScheduler.EXTRA_ID, 0)
        if (id == 0) return
        val title = intent.getStringExtra(RestAlarmScheduler.EXTRA_TITLE) ?: "FORGEN"
        val playSound = intent.getBooleanExtra(RestAlarmScheduler.EXTRA_SOUND, true)
        val vibrate = intent.getBooleanExtra(RestAlarmScheduler.EXTRA_VIBRATE, true)

        RestAlarmScheduler.showFinished(
            context,
            title,
            playSound,
            vibrate,
            silent = false,
        )
    }
}

object RestAlarmScheduler {
    const val ACTION = "io.fitforge.fitforge.REST_ALARM"
    const val EXTRA_ID = "id"
    const val EXTRA_COUNTDOWN_ID = "countdownId"
    const val EXTRA_TITLE = "title"
    const val EXTRA_BODY = "body"
    const val EXTRA_SOUND = "playSound"
    const val EXTRA_VIBRATE = "vibrate"

    const val REST_TAG = "forgen_rest"
    const val REST_NOTIFICATION_ID = 20000

    private const val COUNTDOWN_CHANNEL = "fitforge_rest_countdown"
    private const val DONE_BOTH = "fitforge_rest_done_both"
    private const val DONE_SOUND = "fitforge_rest_done_sound"
    private const val DONE_VIBRATE = "fitforge_rest_done_vibrate"
    private const val LEGACY_SPAN = 200
    private var legacyCleared = false
    private var staleAlarmsCleared = false

    fun schedule(
        context: Context,
        id: Int,
        countdownId: Int,
        atMillis: Long,
        title: String,
        body: String,
        playSound: Boolean,
        vibrate: Boolean,
    ) {
        val app = context.applicationContext
        val manager = app.getSystemService(NotificationManager::class.java) ?: return
        cancelStaleAlarms(app)
        val channelId = trayChannel(app, manager, playSound, vibrate)
        dismissOtherRest(manager, channelId)
        try {
            val countdown = NotificationCompat.Builder(app, channelId)
                .setSmallIcon(R.drawable.ic_stat_forgen)
                .setLargeIcon(notificationLogo(app))
                .setContentTitle(body.ifBlank { "FORGEN" })
                .setWhen(atMillis)
                .setShowWhen(true)
                .setUsesChronometer(true)
                .setChronometerCountDown(true)
                .setOnlyAlertOnce(true)
                .setCategory(Notification.CATEGORY_PROGRESS)
                .setVisibility(Notification.VISIBILITY_PUBLIC)
                .setColor(Color.parseColor("#4A9EFF"))
                .setContentIntent(launchIntent(app, REST_NOTIFICATION_ID))
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                countdown.setSilent(true)
            }
            manager.notify(REST_TAG, REST_NOTIFICATION_ID, countdown.build())
        } catch (_: SecurityException) {
            // Sin permiso de notificaciones no hay barra que mostrar.
        }

        val alarmIntent = Intent(app, RestAlarmReceiver::class.java).apply {
            action = ACTION
            putExtra(EXTRA_ID, id)
            putExtra(EXTRA_COUNTDOWN_ID, countdownId)
            putExtra(EXTRA_TITLE, title)
            putExtra(EXTRA_BODY, body)
            putExtra(EXTRA_SOUND, playSound)
            putExtra(EXTRA_VIBRATE, vibrate)
        }
        val flags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        PendingIntent.getBroadcast(app, id, alarmIntent, PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE)
            ?.cancel()
        val operation = PendingIntent.getBroadcast(app, id, alarmIntent, flags)
        val alarmManager = app.getSystemService(android.app.AlarmManager::class.java) ?: return
        val trigger = atMillis.coerceAtLeast(System.currentTimeMillis() + 250)
        val canExact = Build.VERSION.SDK_INT < Build.VERSION_CODES.S || alarmManager.canScheduleExactAlarms()
        if (canExact) {
            alarmManager.setAlarmClock(
                android.app.AlarmManager.AlarmClockInfo(trigger, launchIntent(app, id)),
                operation,
            )
        } else {
            alarmManager.setAndAllowWhileIdle(android.app.AlarmManager.RTC_WAKEUP, trigger, operation)
        }
    }

    fun cancel(context: Context, id: Int, countdownId: Int, keepVisible: Boolean) {
        val app = context.applicationContext
        cancelStaleAlarms(app)
        if (countdownId != 0 && countdownId != id) cancelAlarm(app, countdownId)
        val alarmIntent = Intent(app, RestAlarmReceiver::class.java).apply { action = ACTION }
        val flags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        val operation = PendingIntent.getBroadcast(app, id, alarmIntent, flags)
        app.getSystemService(android.app.AlarmManager::class.java)?.cancel(operation)
        operation.cancel()
        val manager = app.getSystemService(NotificationManager::class.java) ?: return
        if (!keepVisible) dismissOtherRest(manager, keepChannel = "")
    }

    /// El fin del descanso ocupa el mismo aviso que la cuenta atrás.
    fun showFinished(
        context: Context,
        title: String,
        playSound: Boolean,
        vibrate: Boolean,
        silent: Boolean,
    ) {
        val app = context.applicationContext
        cancelAlarm(app, REST_NOTIFICATION_ID)
        val manager = app.getSystemService(NotificationManager::class.java) ?: return
        val channelId = if (!silent || Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            ensureDoneChannel(app, manager, playSound, vibrate)
        } else {
            ensureCountdownChannel(manager)
            COUNTDOWN_CHANNEL
        }
        dismissOtherRest(manager, channelId)
        if (!silent) {
            // Cancelar y volver a publicar en el mismo canal hace sonar la alerta
            // y sustituye la cuenta atrás. Otro canal la dejaría al lado.
            manager.cancel(REST_TAG, REST_NOTIFICATION_ID)
            manager.cancel(REST_NOTIFICATION_ID)
        }
        val builder = NotificationCompat.Builder(app, channelId)
            .setSmallIcon(R.drawable.ic_stat_forgen)
            .setLargeIcon(notificationLogo(app))
            .setContentTitle(title)
            .setContentText(null)
            .setWhen(System.currentTimeMillis())
            .setShowWhen(true)
            .setAutoCancel(true)
            .setOnlyAlertOnce(silent)
            .setCategory(Notification.CATEGORY_ALARM)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .setColor(Color.parseColor("#4A9EFF"))
            .setContentIntent(launchIntent(app, REST_NOTIFICATION_ID))
        if (silent && Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            builder.setSilent(true)
        }
        try {
            manager.notify(REST_TAG, REST_NOTIFICATION_ID, builder.build())
        } catch (_: SecurityException) {
        }
    }

    private fun notificationLogo(context: Context) =
        BitmapFactory.decodeResource(context.resources, R.drawable.ic_forgen_notification)

    /// Quita avisos de descanso de canales viejos. Conserva el del canal actual
    /// para que [NotificationManager.notify] lo sustituya en el mismo lugar.
    private fun dismissOtherRest(manager: NotificationManager, keepChannel: String) {
        sweepLegacy(manager)
        val active = manager.activeNotifications ?: return
        for (status in active) {
            val channel = status.notification.channelId ?: ""
            val ours = channel.startsWith("fitforge_rest") || status.tag == REST_TAG
            if (!ours) continue
            val sameSlot = status.id == REST_NOTIFICATION_ID &&
                status.tag == REST_TAG &&
                channel == keepChannel
            if (sameSlot) continue
            val tag = status.tag
            if (tag != null) manager.cancel(tag, status.id) else manager.cancel(status.id)
        }
    }

    private fun sweepLegacy(manager: NotificationManager) {
        if (legacyCleared) return
        legacyCleared = true
        for (offset in 0..LEGACY_SPAN) {
            val id = 20000 + offset
            if (id != REST_NOTIFICATION_ID) manager.cancel(REST_TAG, id)
            manager.cancel(id)
            val other = 30000 + offset
            manager.cancel(REST_TAG, other)
            manager.cancel(other)
        }
    }

    private fun cancelStaleAlarms(context: Context) {
        if (staleAlarmsCleared) return
        staleAlarmsCleared = true
        for (offset in 1..LEGACY_SPAN) {
            cancelAlarm(context, 20000 + offset)
        }
    }

    private fun cancelAlarm(context: Context, requestCode: Int) {
        val app = context.applicationContext
        val alarmIntent = Intent(app, RestAlarmReceiver::class.java).apply { action = ACTION }
        val existing = PendingIntent.getBroadcast(
            app,
            requestCode,
            alarmIntent,
            PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE,
        ) ?: return
        app.getSystemService(android.app.AlarmManager::class.java)?.cancel(existing)
        existing.cancel()
    }

    fun launchIntent(context: Context, requestCode: Int): PendingIntent? {
        val launch = context.packageManager.getLaunchIntentForPackage(context.packageName) ?: return null
        launch.flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        val flags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        return PendingIntent.getActivity(context, requestCode, launch, flags)
    }

    fun ensureDoneChannel(
        context: Context,
        manager: NotificationManager,
        playSound: Boolean,
        vibrate: Boolean,
    ): String {
        val id = when {
            playSound && vibrate -> DONE_BOTH
            playSound -> DONE_SOUND
            else -> DONE_VIBRATE
        }
        if (manager.getNotificationChannel(id) != null) return id
        val channel = NotificationChannel(id, "Descanso entre series", NotificationManager.IMPORTANCE_MAX)
        channel.description = "Aviso al terminar el descanso entre series"
        channel.enableVibration(vibrate)
        channel.lockscreenVisibility = Notification.VISIBILITY_PUBLIC
        if (playSound) {
            val sound = Uri.parse("android.resource://${context.packageName}/raw/rest_timer_bell")
            val attrs = AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_ALARM)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build()
            channel.setSound(sound, attrs)
        } else {
            channel.setSound(null, null)
        }
        manager.createNotificationChannel(channel)
        return id
    }

    private fun trayChannel(
        context: Context,
        manager: NotificationManager,
        playSound: Boolean,
        vibrate: Boolean,
    ): String {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            ensureDoneChannel(context, manager, playSound, vibrate)
        } else {
            ensureCountdownChannel(manager)
            COUNTDOWN_CHANNEL
        }
    }

    private fun ensureCountdownChannel(manager: NotificationManager) {
        if (manager.getNotificationChannel(COUNTDOWN_CHANNEL) != null) return
        val channel = NotificationChannel(
            COUNTDOWN_CHANNEL,
            "Descanso en curso",
            NotificationManager.IMPORTANCE_DEFAULT,
        )
        channel.setSound(null, null)
        channel.enableVibration(false)
        channel.lockscreenVisibility = Notification.VISIBILITY_PUBLIC
        manager.createNotificationChannel(channel)
    }
}
