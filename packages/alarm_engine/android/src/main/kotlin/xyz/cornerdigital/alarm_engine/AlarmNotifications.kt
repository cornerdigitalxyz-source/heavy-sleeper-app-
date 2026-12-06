package xyz.cornerdigital.alarm_engine

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent

object AlarmNotifications {
    const val CHANNEL_RINGING = "alarm_ringing"
    private const val CHANNEL_PROBLEMS = "alarm_problems"
    const val RINGING_ID = 4201
    private const val PROBLEM_ID = 4202
    const val EXTRA_FROM_ALARM = "xyz.cornerdigital.alarm_engine.FROM_ALARM"

    fun ensureChannels(context: Context) {
        val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        nm.createNotificationChannel(
            NotificationChannel(CHANNEL_RINGING, "Ringing alarms", NotificationManager.IMPORTANCE_HIGH).apply {
                description = "Shown while an alarm is ringing."
                // The service plays sound and vibration itself, with escalation.
                setSound(null, null)
                enableVibration(false)
                lockscreenVisibility = Notification.VISIBILITY_PUBLIC
            },
        )
        nm.createNotificationChannel(
            NotificationChannel(CHANNEL_PROBLEMS, "Alarm problems", NotificationManager.IMPORTANCE_HIGH).apply {
                description = "Missed alarms and settings that stop alarms ringing."
            },
        )
    }

    fun launchAppIntent(context: Context, alarmId: Long): PendingIntent? {
        val launch = context.packageManager.getLaunchIntentForPackage(context.packageName) ?: return null
        launch.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
        launch.putExtra(EXTRA_FROM_ALARM, alarmId)
        return PendingIntent.getActivity(
            context, alarmId.toInt(), launch,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
    }

    fun ringing(context: Context, entry: AlarmStore.Entry, stageName: String): Notification {
        val spec = entry.spec
        val open = launchAppIntent(context, spec.alarmId)
        val builder = Notification.Builder(context, CHANNEL_RINGING)
            .setSmallIcon(android.R.drawable.ic_lock_idle_alarm)
            .setContentTitle(spec.label.ifBlank { "Alarm" })
            .setContentText(
                if (spec.challengeType == "none") "Stage: $stageName" else "Open to complete your wake-up challenge",
            )
            .setCategory(Notification.CATEGORY_ALARM)
            .setOngoing(true)
            .setAutoCancel(false)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
        if (open != null) {
            builder.setContentIntent(open).setFullScreenIntent(open, true)
            builder.addAction(Notification.Action.Builder(null, "Open", open).build())
        }
        if (entry.snoozesUsed < spec.maxSnoozes) {
            builder.addAction(
                Notification.Action.Builder(null, "Snooze ${spec.snoozeMinutes} min", serviceAction(context, AlarmService.ACTION_SNOOZE, spec.alarmId)).build(),
            )
        }
        // Without a challenge, the alarm can be stopped from the notification.
        if (spec.challengeType == "none") {
            builder.addAction(
                Notification.Action.Builder(null, "Dismiss", serviceAction(context, AlarmService.ACTION_DISMISS, spec.alarmId)).build(),
            )
        }
        return builder.build()
    }

    private fun serviceAction(context: Context, action: String, alarmId: Long): PendingIntent {
        val intent = Intent(context, AlarmService::class.java).setAction(action)
            .putExtra(AlarmReceiver.EXTRA_ALARM_ID, alarmId)
        return PendingIntent.getForegroundService(
            context, (alarmId * 16 + action.hashCode() % 8).toInt(), intent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
    }

    fun showProblem(context: Context, title: String, text: String) {
        ensureChannels(context)
        val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val builder = Notification.Builder(context, CHANNEL_PROBLEMS)
            .setSmallIcon(android.R.drawable.stat_notify_error)
            .setContentTitle(title)
            .setContentText(text)
            .setStyle(Notification.BigTextStyle().bigText(text))
            .setAutoCancel(true)
        launchAppIntent(context, -1)?.let { builder.setContentIntent(it) }
        nm.notify(PROBLEM_ID, builder.build())
    }
}
