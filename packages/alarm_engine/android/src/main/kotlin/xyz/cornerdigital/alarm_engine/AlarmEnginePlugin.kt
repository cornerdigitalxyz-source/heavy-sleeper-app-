package xyz.cornerdigital.alarm_engine

import android.app.Activity
import android.app.AlarmManager
import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.hardware.Sensor
import android.hardware.SensorManager
import android.media.AudioManager
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.os.Vibrator
import android.os.VibratorManager
import android.provider.Settings
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import java.time.ZoneId
import java.time.ZonedDateTime

/**
 * Native side of the alarm engine: capabilities, reliability checks, and
 * scheduling/ringing through [AlarmScheduler] and [AlarmService].
 */
class AlarmEnginePlugin : FlutterPlugin, ActivityAware, AlarmEngineHostApi {
    private lateinit var context: Context
    private var flutterApi: AlarmEngineFlutterApi? = null
    private var activity: Activity? = null
    private val scope = CoroutineScope(Dispatchers.Main)

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        AlarmEngineHostApi.setUp(binding.binaryMessenger, this)
        flutterApi = AlarmEngineFlutterApi(binding.binaryMessenger)
        AlarmNotifications.ensureChannels(context)
        AlarmService.listener = { state ->
            scope.launch {
                applyLockScreenFlags(state != null)
                try {
                    flutterApi?.onRingingChanged(state)
                } catch (e: Exception) {
                    // Flutter side not listening yet; it reads getRingingAlarm() on start.
                }
            }
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        AlarmEngineHostApi.setUp(binding.binaryMessenger, null)
        AlarmService.listener = null
        flutterApi = null
    }

    // ---------------------------------------------------------------- activity

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
        applyLockScreenFlags(AlarmService.ringingState != null)
    }

    override fun onDetachedFromActivityForConfigChanges() { activity = null }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        onAttachedToActivity(binding)
    }

    override fun onDetachedFromActivity() { activity = null }

    /** Shows the app over the lock screen only while an alarm is ringing. */
    private fun applyLockScreenFlags(ringing: Boolean) {
        val a = activity ?: return
        a.setShowWhenLocked(ringing)
        a.setTurnScreenOn(ringing)
    }

    // ---------------------------------------------------------------- alarms

    override suspend fun schedule(spec: AlarmSpec): Long {
        val scheduler = AlarmScheduler(context)
        if (!scheduler.canScheduleExact()) {
            throw FlutterError("exact_alarm_denied", "Exact alarm permission is off", null)
        }
        return scheduler.scheduleNext(spec, ZonedDateTime.now(ZoneId.systemDefault()))
    }

    override suspend fun cancel(alarmId: Long) {
        AlarmScheduler(context).cancel(alarmId)
        if (AlarmService.ringingState?.alarmId == alarmId) {
            AlarmService.sendAction(context, AlarmService.ACTION_DISMISS, alarmId)
        }
    }

    override suspend fun scheduledAlarmIds(): List<Long> = AlarmScheduler(context).scheduledIds()

    override fun getRingingAlarm(): RingingAlarm? = AlarmService.ringingState

    override suspend fun dismiss(alarmId: Long) {
        AlarmService.sendAction(context, AlarmService.ACTION_DISMISS, alarmId)
    }

    override suspend fun snooze(alarmId: Long): Boolean {
        val entry = AlarmStore(context).get(alarmId) ?: return false
        if (entry.snoozesUsed >= entry.spec.maxSnoozes) return false
        AlarmService.sendAction(context, AlarmService.ACTION_SNOOZE, alarmId)
        return true
    }

    override suspend fun scheduleTest(spec: AlarmSpec, seconds: Long) {
        val scheduler = AlarmScheduler(context)
        if (!scheduler.canScheduleExact()) {
            throw FlutterError("exact_alarm_denied", "Exact alarm permission is off", null)
        }
        scheduler.scheduleAt(spec, System.currentTimeMillis() + seconds * 1000L, isTest = true)
    }

    // ---------------------------------------------------------------- capabilities

    override fun getCapabilities(): DeviceCapabilities {
        val pm = context.packageManager
        val sensors = context.getSystemService(Context.SENSOR_SERVICE) as SensorManager
        val vibrator = vibrator()
        return DeviceCapabilities(
            platform = "android",
            osVersion = Build.VERSION.RELEASE ?: "",
            sdkInt = Build.VERSION.SDK_INT.toLong(),
            manufacturer = Build.MANUFACTURER ?: "",
            model = Build.MODEL ?: "",
            hasFlash = pm.hasSystemFeature(PackageManager.FEATURE_CAMERA_FLASH),
            hasVibrator = vibrator?.hasVibrator() == true,
            hasAmplitudeControl = vibrator?.hasAmplitudeControl() == true,
            hasAccelerometer = sensors.getDefaultSensor(Sensor.TYPE_ACCELEROMETER) != null,
            hasGyroscope = sensors.getDefaultSensor(Sensor.TYPE_GYROSCOPE) != null,
            hasProximity = sensors.getDefaultSensor(Sensor.TYPE_PROXIMITY) != null,
            hasLightSensor = sensors.getDefaultSensor(Sensor.TYPE_LIGHT) != null,
            hasStepCounter = sensors.getDefaultSensor(Sensor.TYPE_STEP_COUNTER) != null,
            hasMicrophone = pm.hasSystemFeature(PackageManager.FEATURE_MICROPHONE),
            alarmKitAvailable = false,
        )
    }

    private fun vibrator(): Vibrator? =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            (context.getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as? VibratorManager)
                ?.defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            context.getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator
        }

    // ---------------------------------------------------------------- reliability

    override suspend fun getReliabilityChecks(): List<ReliabilityCheck> = listOf(
        exactAlarmCheck(),
        fullScreenIntentCheck(),
        notificationsCheck(),
        batteryOptimisationCheck(),
        alarmVolumeCheck(),
        doNotDisturbCheck(),
        oemBatteryCheck(),
    )

    private fun exactAlarmCheck(): ReliabilityCheck {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) {
            return ReliabilityCheck(id = CheckIds.EXACT_ALARM, state = CheckState.OK, canOpenSettings = false)
        }
        val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        return ReliabilityCheck(
            id = CheckIds.EXACT_ALARM,
            state = if (am.canScheduleExactAlarms()) CheckState.OK else CheckState.BLOCKED,
            canOpenSettings = true,
        )
    }

    private fun fullScreenIntentCheck(): ReliabilityCheck {
        if (Build.VERSION.SDK_INT < 34) {
            return ReliabilityCheck(id = CheckIds.FULL_SCREEN, state = CheckState.OK, canOpenSettings = false)
        }
        val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        return ReliabilityCheck(
            id = CheckIds.FULL_SCREEN,
            // Without it the alarm still rings, but as a heads-up notification.
            state = if (nm.canUseFullScreenIntent()) CheckState.OK else CheckState.WARNING,
            canOpenSettings = true,
        )
    }

    private fun notificationsCheck(): ReliabilityCheck {
        val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val enabled = nm.areNotificationsEnabled()
        return ReliabilityCheck(
            id = CheckIds.NOTIFICATIONS,
            // The ringing screen is launched from a notification, so this blocks alarms.
            state = if (enabled) CheckState.OK else CheckState.BLOCKED,
            canOpenSettings = true,
        )
    }

    private fun batteryOptimisationCheck(): ReliabilityCheck {
        val pm = context.getSystemService(Context.POWER_SERVICE) as PowerManager
        return ReliabilityCheck(
            id = CheckIds.BATTERY_OPTIMISATION,
            state = if (pm.isIgnoringBatteryOptimizations(context.packageName)) CheckState.OK else CheckState.WARNING,
            canOpenSettings = true,
        )
    }

    private fun alarmVolumeCheck(): ReliabilityCheck {
        val audio = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
        val current = audio.getStreamVolume(AudioManager.STREAM_ALARM)
        val max = audio.getStreamMaxVolume(AudioManager.STREAM_ALARM)
        val state = when {
            current == 0 -> CheckState.WARNING
            max > 0 && current * 3 < max -> CheckState.WARNING
            else -> CheckState.OK
        }
        return ReliabilityCheck(
            id = CheckIds.ALARM_VOLUME,
            state = state,
            detail = "$current/$max",
            canOpenSettings = true,
        )
    }

    private fun doNotDisturbCheck(): ReliabilityCheck {
        val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        // Alarms pass through normal Do Not Disturb. "Total silence" blocks them.
        val state = if (nm.currentInterruptionFilter == NotificationManager.INTERRUPTION_FILTER_NONE) {
            CheckState.BLOCKED
        } else {
            CheckState.OK
        }
        return ReliabilityCheck(id = CheckIds.DO_NOT_DISTURB, state = state, canOpenSettings = true)
    }

    private fun oemBatteryCheck(): ReliabilityCheck {
        val aggressive = OemBatteryPolicy.isAggressive(Build.MANUFACTURER)
        return ReliabilityCheck(
            id = CheckIds.OEM_BATTERY,
            // The app cannot read these vendor settings, so the best it can say is "check".
            state = if (aggressive) CheckState.UNKNOWN else CheckState.NOT_APPLICABLE,
            detail = Build.MANUFACTURER,
            canOpenSettings = aggressive,
        )
    }

    // ---------------------------------------------------------------- settings

    override fun openSettingsFor(checkId: String): Boolean {
        val pkg = context.packageName
        val packageUri = Uri.parse("package:$pkg")
        val intent: Intent = when (checkId) {
            CheckIds.EXACT_ALARM ->
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                    Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM, packageUri)
                } else {
                    return false
                }
            CheckIds.FULL_SCREEN ->
                if (Build.VERSION.SDK_INT >= 34) {
                    Intent(Settings.ACTION_MANAGE_APP_USE_FULL_SCREEN_INTENT, packageUri)
                } else {
                    return false
                }
            CheckIds.NOTIFICATIONS ->
                Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                    .putExtra(Settings.EXTRA_APP_PACKAGE, pkg)
            CheckIds.BATTERY_OPTIMISATION ->
                Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS)
            CheckIds.ALARM_VOLUME -> Intent(Settings.ACTION_SOUND_SETTINGS)
            CheckIds.DO_NOT_DISTURB -> Intent(Settings.ACTION_ZEN_MODE_PRIORITY_SETTINGS)
            CheckIds.OEM_BATTERY -> Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, packageUri)
            else -> return false
        }
        return launch(intent) || launch(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, packageUri))
    }

    private fun launch(intent: Intent): Boolean = try {
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        if (intent.resolveActivity(context.packageManager) == null) {
            false
        } else {
            context.startActivity(intent)
            true
        }
    } catch (e: Exception) {
        false
    }

    override suspend fun requestAlarmAuthorization(): CheckState = exactAlarmCheck().state
}

/** Identifiers shared with the Dart reliability screen. */
object CheckIds {
    const val EXACT_ALARM = "exact_alarm"
    const val FULL_SCREEN = "full_screen_intent"
    const val NOTIFICATIONS = "notifications"
    const val BATTERY_OPTIMISATION = "battery_optimisation"
    const val ALARM_VOLUME = "alarm_volume"
    const val DO_NOT_DISTURB = "do_not_disturb"
    const val OEM_BATTERY = "oem_battery"
}

/**
 * Manufacturers known to add background restrictions on top of stock Android.
 * Source list: community-maintained reports (dontkillmyapp.com). Re-check before each release.
 */
object OemBatteryPolicy {
    private val aggressive = setOf(
        "samsung", "xiaomi", "redmi", "poco", "huawei", "honor", "oneplus",
        "oppo", "realme", "vivo", "meizu", "asus", "nokia", "tecno", "infinix",
    )

    fun isAggressive(manufacturer: String?): Boolean {
        val name = manufacturer?.trim()?.lowercase() ?: return false
        return name in aggressive
    }
}
