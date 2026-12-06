package xyz.cornerdigital.alarm_engine

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import java.time.Instant
import java.time.ZoneId
import java.time.ZonedDateTime

/**
 * Registers alarms with Android using setAlarmClock, the most reliable
 * scheduling API: it wakes the device from Doze, shows in the status bar and
 * lets the app start its foreground service when it fires.
 */
class AlarmScheduler(private val context: Context) {
    private val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
    private val store = AlarmStore(context)

    fun canScheduleExact(): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.S || alarmManager.canScheduleExactAlarms()

    /** Schedules the next occurrence from the rule. Returns its epoch ms. */
    fun scheduleNext(spec: AlarmSpec, now: ZonedDateTime = ZonedDateTime.now(ZoneId.systemDefault())): Long {
        val next = NextRing.after(
            spec.hour.toInt(), spec.minute.toInt(), spec.weekdays.map { it.toInt() }.toSet(), now,
        ).toInstant().toEpochMilli()
        val entry = AlarmStore.Entry(spec, nextRingAt = next, occurrenceAt = next, snoozesUsed = 0)
        store.put(entry)
        register(entry)
        return next
    }

    fun scheduleAt(spec: AlarmSpec, at: Long, isTest: Boolean = false) {
        val entry = AlarmStore.Entry(spec, nextRingAt = at, occurrenceAt = at, snoozesUsed = 0, isTest = isTest)
        store.put(entry)
        register(entry)
    }

    /** Re-registers an entry already in the store (snooze, reboot). */
    fun register(entry: AlarmStore.Entry) {
        cancelOsAlarms(entry.spec.alarmId)
        val id = entry.spec.alarmId
        setAlarmClock(entry.nextRingAt, ringIntent(id, KIND_MAIN))
        // Backups follow the current ring time and are cancelled only when the
        // alarm is dismissed through the app.
        val interval = entry.spec.backupIntervalMinutes * 60_000L
        for (i in 1..entry.spec.backupCount.toInt().coerceAtMost(MAX_BACKUPS)) {
            setAlarmClock(entry.nextRingAt + interval * i, ringIntent(id, KIND_BACKUP_BASE + i))
        }
    }

    fun snooze(alarmId: Long, nowMs: Long = System.currentTimeMillis()): Boolean {
        val entry = store.get(alarmId) ?: return false
        if (entry.snoozesUsed >= entry.spec.maxSnoozes) return false
        val updated = entry.copy(
            nextRingAt = nowMs + entry.spec.snoozeMinutes * 60_000L,
            snoozesUsed = entry.snoozesUsed + 1,
        )
        store.put(updated)
        register(updated)
        return true
    }

    /** After a dismissal: schedule the next occurrence, or forget a one-off. */
    fun completeOccurrence(alarmId: Long) {
        val entry = store.get(alarmId) ?: return
        cancelOsAlarms(alarmId)
        if (entry.spec.weekdays.isEmpty() || entry.isTest) {
            store.remove(alarmId)
        } else {
            val after = ZonedDateTime.ofInstant(
                Instant.ofEpochMilli(maxOf(entry.occurrenceAt, System.currentTimeMillis())),
                ZoneId.systemDefault(),
            )
            scheduleNext(entry.spec, after)
        }
    }

    fun cancel(alarmId: Long) {
        cancelOsAlarms(alarmId)
        store.remove(alarmId)
    }

    /**
     * After reboot, app update, time or time-zone change. Repeating alarms are
     * recomputed from their rule; a one-off whose time passed while the phone
     * was off is reported as missed.
     */
    fun restoreAll(onMissed: (AlarmStore.Entry) -> Unit) {
        val nowMs = System.currentTimeMillis()
        for (entry in store.all()) {
            when {
                entry.isTest -> store.remove(entry.spec.alarmId)
                entry.spec.weekdays.isNotEmpty() && entry.snoozesUsed == 0 -> scheduleNext(entry.spec)
                entry.nextRingAt > nowMs -> register(entry)
                else -> {
                    onMissed(entry)
                    if (entry.spec.weekdays.isEmpty()) cancel(entry.spec.alarmId) else scheduleNext(entry.spec)
                }
            }
        }
    }

    fun scheduledIds(): List<Long> = store.all().filter { !it.isTest }.map { it.spec.alarmId }

    private fun setAlarmClock(at: Long, operation: PendingIntent) {
        val show = context.packageManager.getLaunchIntentForPackage(context.packageName)?.let {
            PendingIntent.getActivity(context, 0, it, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
        }
        alarmManager.setAlarmClock(AlarmManager.AlarmClockInfo(at, show), operation)
    }

    private fun cancelOsAlarms(alarmId: Long) {
        alarmManager.cancel(ringIntent(alarmId, KIND_MAIN))
        for (i in 1..MAX_BACKUPS) alarmManager.cancel(ringIntent(alarmId, KIND_BACKUP_BASE + i))
    }

    private fun ringIntent(alarmId: Long, kind: Int): PendingIntent {
        val intent = Intent(context, AlarmReceiver::class.java)
            .setAction(AlarmReceiver.ACTION_RING)
            .putExtra(AlarmReceiver.EXTRA_ALARM_ID, alarmId)
            .putExtra(AlarmReceiver.EXTRA_IS_BACKUP, kind != KIND_MAIN)
        val requestCode = (alarmId * 16 + kind).toInt()
        return PendingIntent.getBroadcast(
            context, requestCode, intent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
    }

    companion object {
        const val MAX_BACKUPS = 10
        private const val KIND_MAIN = 0
        private const val KIND_BACKUP_BASE = 1
    }
}
