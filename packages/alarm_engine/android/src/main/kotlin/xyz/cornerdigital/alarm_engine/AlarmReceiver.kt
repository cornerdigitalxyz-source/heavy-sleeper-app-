package xyz.cornerdigital.alarm_engine

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/** Fired by AlarmManager at ring time. Starts the ringing service. */
class AlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != ACTION_RING) return
        val alarmId = intent.getLongExtra(EXTRA_ALARM_ID, -1)
        if (alarmId < 0) return
        val isBackup = intent.getBooleanExtra(EXTRA_IS_BACKUP, false)
        AlarmService.start(context, alarmId, isBackup)
    }

    companion object {
        const val ACTION_RING = "xyz.cornerdigital.alarm_engine.RING"
        const val EXTRA_ALARM_ID = "alarm_id"
        const val EXTRA_IS_BACKUP = "is_backup"
    }
}
