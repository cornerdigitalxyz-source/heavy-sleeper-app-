package xyz.cornerdigital.alarm_engine

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * Re-registers alarms after a reboot, app update, clock change, time-zone
 * change, or when exact-alarm permission is granted. Never starts a
 * foreground service (Android 14+ forbids that from BOOT_COMPLETED).
 */
class RestoreReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val scheduler = AlarmScheduler(context)
        if (!scheduler.canScheduleExact()) {
            AlarmNotifications.showProblem(
                context,
                "Alarms are switched off",
                "Allow \"Alarms & reminders\" for this app so your alarms can ring.",
            )
            return
        }
        scheduler.restoreAll { missed ->
            AlarmNotifications.showProblem(
                context,
                "Missed alarm",
                "Your ${missed.spec.label.ifBlank { "alarm" }} could not ring because the phone was off.",
            )
        }
    }
}
