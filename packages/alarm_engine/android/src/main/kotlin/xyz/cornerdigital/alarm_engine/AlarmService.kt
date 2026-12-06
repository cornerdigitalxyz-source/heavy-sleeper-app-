package xyz.cornerdigital.alarm_engine

import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.hardware.camera2.CameraCharacteristics
import android.hardware.camera2.CameraManager
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.MediaPlayer
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import android.os.VibrationAttributes
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import android.speech.tts.TextToSpeech
import kotlin.math.ceil

/**
 * Foreground service that rings an alarm and escalates through its stages.
 * Runs independently of Flutter: if the UI never loads, the alarm still rings.
 */
class AlarmService : Service() {
    private val handler = Handler(Looper.getMainLooper())
    private lateinit var audio: AudioManager
    private var player: MediaPlayer? = null
    private var focusRequest: AudioFocusRequest? = null
    private var playingSound: String? = null
    private var originalAlarmVolume: Int? = null
    private var wakeLock: PowerManager.WakeLock? = null
    private var tts: TextToSpeech? = null
    private var torchCameraId: String? = null
    private var torchOn = false
    private var entry: AlarmStore.Entry? = null
    private var stageIndex = 0

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        audio = getSystemService(Context.AUDIO_SERVICE) as AudioManager
        AlarmNotifications.ensureChannels(this)
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val alarmId = intent?.getLongExtra(AlarmReceiver.EXTRA_ALARM_ID, -1) ?: -1
        when (intent?.action) {
            ACTION_SNOOZE, ACTION_DISMISS -> {
                // Notification actions start this service as a foreground service,
                // which must call startForeground even if it stops right away.
                if (entry == null) startInForeground(null)
                if (intent?.action == ACTION_SNOOZE) snooze(alarmId) else dismiss(alarmId)
                return START_NOT_STICKY
            }
        }
        val stored = AlarmStore(this).get(alarmId)
        if (stored == null) {
            // Must still call startForeground before stopping, or Android raises an error.
            startInForeground(null)
            stopSelfCleanly()
            return START_NOT_STICKY
        }
        val current = entry
        if (current != null && current.spec.alarmId == alarmId) {
            // Already ringing: a backup firing means the user has not responded,
            // so jump straight to the final stage.
            if (intent?.getBooleanExtra(AlarmReceiver.EXTRA_IS_BACKUP, false) == true) {
                enterStage(current.spec.stages.lastIndex)
            }
            return START_NOT_STICKY
        }
        if (current != null) stopEffects() // A different alarm takes over.
        begin(stored, fromBackup = intent?.getBooleanExtra(AlarmReceiver.EXTRA_IS_BACKUP, false) == true)
        return START_NOT_STICKY
    }

    private fun begin(stored: AlarmStore.Entry, fromBackup: Boolean) {
        entry = stored
        startInForeground(stored)
        acquireWakeLock()
        originalAlarmVolume = audio.getStreamVolume(AudioManager.STREAM_ALARM)
        takeAudioFocus()
        val stages = stored.spec.stages
        if (fromBackup) {
            enterStage(stages.lastIndex)
        } else {
            for ((i, stage) in stages.withIndex()) {
                handler.postDelayed({ enterStage(i) }, stage.startAfterSeconds * 1000L)
            }
        }
        // Safety cap: stop after an hour past the last stage and report it.
        val lastStart = stages.lastOrNull()?.startAfterSeconds ?: 0
        handler.postDelayed({ giveUp() }, (lastStart + MAX_RING_SECONDS) * 1000L)
    }

    private fun startInForeground(stored: AlarmStore.Entry?) {
        val notification = if (stored != null) {
            AlarmNotifications.ringing(this, stored, stored.spec.stages.firstOrNull()?.name ?: "")
        } else {
            android.app.Notification.Builder(this, AlarmNotifications.CHANNEL_RINGING)
                .setSmallIcon(android.R.drawable.ic_lock_idle_alarm).build()
        }
        if (Build.VERSION.SDK_INT >= 34) {
            startForeground(AlarmNotifications.RINGING_ID, notification, ServiceInfo.FOREGROUND_SERVICE_TYPE_SYSTEM_EXEMPTED)
        } else {
            startForeground(AlarmNotifications.RINGING_ID, notification)
        }
    }

    private fun enterStage(index: Int) {
        val e = entry ?: return
        val stage = e.spec.stages.getOrNull(index) ?: return
        if (index < stageIndex && ringingState != null) return
        stageIndex = index
        playSound(stage.soundId)
        rampVolume(stage.startVolume, stage.endVolume, stage.rampSeconds)
        vibrate(stage.vibrationLevel.toInt())
        if (stage.torch) startTorch() else stopTorch()
        stage.spokenMessage?.let { speak(it) }
        publish(e, index)
    }

    private fun publish(e: AlarmStore.Entry, index: Int) {
        val stage = e.spec.stages[index]
        val state = RingingAlarm(
            alarmId = e.spec.alarmId,
            label = e.spec.label,
            ringAtEpochMs = e.nextRingAt,
            currentStage = index.toLong(),
            stageCount = e.spec.stages.size.toLong(),
            screenFlash = stage.screenFlash,
            challengeType = e.spec.challengeType,
            challengeDifficulty = e.spec.challengeDifficulty,
            snoozesLeft = (e.spec.maxSnoozes - e.snoozesUsed).coerceAtLeast(0),
            snoozeMinutes = e.spec.snoozeMinutes,
        )
        ringingState = state
        listener?.invoke(state)
    }

    // ------------------------------------------------------------ sound

    private fun playSound(soundId: String) {
        if (playingSound == soundId && player?.isPlaying == true) return
        player?.release()
        val res = soundRes(soundId)
        player = try {
            MediaPlayer().apply {
                setAudioAttributes(
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_ALARM)
                        .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                        .build(),
                )
                setDataSource(this@AlarmService, Uri.parse("android.resource://$packageName/$res"))
                isLooping = true
                prepare()
                start()
            }
        } catch (e: Exception) {
            null
        }
        if (player == null) playFallback()
        playingSound = soundId
    }

    /** If the bundled sound fails, use the system alarm sound. */
    private fun playFallback() {
        val uri = android.media.RingtoneManager.getDefaultUri(android.media.RingtoneManager.TYPE_ALARM) ?: return
        player = try {
            MediaPlayer().apply {
                setAudioAttributes(AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_ALARM).build())
                setDataSource(this@AlarmService, uri)
                isLooping = true
                prepare()
                start()
            }
        } catch (e: Exception) {
            null
        }
    }

    private fun soundRes(soundId: String): Int = when (soundId) {
        "gentle_chimes" -> R.raw.gentle_chimes
        "rising_bells" -> R.raw.rising_bells
        "emergency_siren" -> R.raw.emergency_siren
        else -> R.raw.klaxon
    }

    private var rampRunnable: Runnable? = null

    /** Steps the alarm stream volume from [from] to [to] of maximum. */
    private fun rampVolume(from: Double, to: Double, seconds: Long) {
        rampRunnable?.let { handler.removeCallbacks(it) }
        val max = audio.getStreamMaxVolume(AudioManager.STREAM_ALARM)
        val start = ceil(from.coerceIn(0.05, 1.0) * max).toInt().coerceIn(1, max)
        val end = ceil(to.coerceIn(0.05, 1.0) * max).toInt().coerceIn(1, max)
        setAlarmVolume(start)
        if (end <= start || seconds <= 0) {
            setAlarmVolume(end)
            return
        }
        val steps = end - start
        val stepMs = (seconds * 1000L) / steps
        var level = start
        val r = object : Runnable {
            override fun run() {
                level += 1
                setAlarmVolume(level)
                if (level < end) handler.postDelayed(this, stepMs)
            }
        }
        rampRunnable = r
        handler.postDelayed(r, stepMs)
    }

    private fun setAlarmVolume(index: Int) {
        try {
            audio.setStreamVolume(AudioManager.STREAM_ALARM, index, 0)
        } catch (e: SecurityException) {
            // Some Do Not Disturb settings block volume changes; keep ringing.
        }
    }

    private fun speak(text: String) {
        val existing = tts
        if (existing != null) {
            existing.speak(text, TextToSpeech.QUEUE_FLUSH, null, "wake")
            return
        }
        tts = TextToSpeech(this) { status ->
            if (status == TextToSpeech.SUCCESS) {
                tts?.setAudioAttributes(AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_ALARM).build())
                tts?.speak(text, TextToSpeech.QUEUE_FLUSH, null, "wake")
            }
        }
    }

    // ------------------------------------------------------------ vibration

    private fun vibrator(): Vibrator? =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            (getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as? VibratorManager)?.defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator
        }

    private fun vibrate(level: Int) {
        val v = vibrator() ?: return
        v.cancel()
        if (level <= 0 || !v.hasVibrator()) return
        val (timings, amplitudes) = when (level) {
            1 -> longArrayOf(0, 400, 1200) to intArrayOf(0, 120, 0)
            2 -> longArrayOf(0, 700, 500) to intArrayOf(0, 200, 0)
            else -> longArrayOf(0, 1000, 200, 1000, 200) to intArrayOf(0, 255, 0, 255, 0)
        }
        val effect = if (v.hasAmplitudeControl()) {
            VibrationEffect.createWaveform(timings, amplitudes, 0)
        } else {
            VibrationEffect.createWaveform(timings, 0)
        }
        if (Build.VERSION.SDK_INT >= 33) {
            v.vibrate(effect, VibrationAttributes.createForUsage(VibrationAttributes.USAGE_ALARM))
        } else {
            @Suppress("DEPRECATION")
            v.vibrate(effect, AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_ALARM).build())
        }
    }

    // ------------------------------------------------------------ torch

    private val torchBlink = object : Runnable {
        override fun run() {
            val id = torchCameraId ?: return
            torchOn = !torchOn
            try {
                (getSystemService(Context.CAMERA_SERVICE) as CameraManager).setTorchMode(id, torchOn)
            } catch (e: Exception) {
                torchCameraId = null
                return
            }
            handler.postDelayed(this, 400)
        }
    }

    private fun startTorch() {
        if (torchCameraId != null) return
        val cm = getSystemService(Context.CAMERA_SERVICE) as CameraManager
        torchCameraId = try {
            cm.cameraIdList.firstOrNull {
                cm.getCameraCharacteristics(it).get(CameraCharacteristics.FLASH_INFO_AVAILABLE) == true
            }
        } catch (e: Exception) {
            null
        }
        if (torchCameraId != null) handler.post(torchBlink)
    }

    private fun stopTorch() {
        handler.removeCallbacks(torchBlink)
        val id = torchCameraId ?: return
        torchCameraId = null
        try {
            (getSystemService(Context.CAMERA_SERVICE) as CameraManager).setTorchMode(id, false)
        } catch (e: Exception) {
            // Camera in use elsewhere; nothing to turn off.
        }
        torchOn = false
    }

    // ------------------------------------------------------------ lifecycle

    private fun acquireWakeLock() {
        val pm = getSystemService(Context.POWER_SERVICE) as PowerManager
        wakeLock = pm.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "alarm_engine:ringing").apply {
            acquire((MAX_RING_SECONDS + 3600) * 1000L)
        }
    }

    private fun snooze(alarmId: Long) {
        val ok = AlarmScheduler(this).snooze(alarmId)
        // No snoozes left: keep ringing. If nothing is ringing, just stop.
        if (ok || entry == null) finishRinging()
    }

    private fun dismiss(alarmId: Long) {
        AlarmScheduler(this).completeOccurrence(alarmId)
        finishRinging()
    }

    private fun giveUp() {
        val e = entry ?: return
        AlarmNotifications.showProblem(
            this, "Alarm stopped after an hour",
            "${e.spec.label.ifBlank { "Your alarm" }} rang for over an hour without being dismissed.",
        )
        AlarmScheduler(this).completeOccurrence(e.spec.alarmId)
        finishRinging()
    }

    private fun finishRinging() {
        stopEffects()
        ringingState = null
        listener?.invoke(null)
        stopSelfCleanly()
    }

    /**
     * Takes lasting audio focus so other audio, including Wakara's own sleep
     * sounds, stops for the alarm and does not resume by itself afterwards.
     */
    private fun takeAudioFocus() {
        if (focusRequest != null) return
        val request = AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN)
            .setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_ALARM)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build()
            )
            .setOnAudioFocusChangeListener { /* the alarm keeps ringing regardless */ }
            .build()
        audio.requestAudioFocus(request)
        focusRequest = request
    }

    private fun releaseAudioFocus() {
        focusRequest?.let { audio.abandonAudioFocusRequest(it) }
        focusRequest = null
    }

    private fun stopEffects() {
        handler.removeCallbacksAndMessages(null)
        releaseAudioFocus()
        player?.release()
        player = null
        playingSound = null
        vibrator()?.cancel()
        stopTorch()
        tts?.stop()
        originalAlarmVolume?.let { setAlarmVolume(it) }
        originalAlarmVolume = null
        entry = null
        stageIndex = 0
    }

    private fun stopSelfCleanly() {
        stopForeground(STOP_FOREGROUND_REMOVE)
        wakeLock?.let { if (it.isHeld) it.release() }
        wakeLock = null
        stopSelf()
    }

    override fun onDestroy() {
        stopEffects()
        tts?.shutdown()
        tts = null
        ringingState = null
        super.onDestroy()
    }

    companion object {
        const val ACTION_START = "xyz.cornerdigital.alarm_engine.START"
        const val ACTION_SNOOZE = "xyz.cornerdigital.alarm_engine.SNOOZE"
        const val ACTION_DISMISS = "xyz.cornerdigital.alarm_engine.DISMISS"
        private const val MAX_RING_SECONDS = 3600L

        /** The alarm currently ringing in this process, if any. */
        @Volatile
        var ringingState: RingingAlarm? = null
            private set

        /** Set by the plugin to forward ringing changes to Flutter. */
        @Volatile
        var listener: ((RingingAlarm?) -> Unit)? = null

        fun start(context: Context, alarmId: Long, isBackup: Boolean) {
            val intent = Intent(context, AlarmService::class.java)
                .setAction(ACTION_START)
                .putExtra(AlarmReceiver.EXTRA_ALARM_ID, alarmId)
                .putExtra(AlarmReceiver.EXTRA_IS_BACKUP, isBackup)
            context.startForegroundService(intent)
        }

        fun sendAction(context: Context, action: String, alarmId: Long) {
            val intent = Intent(context, AlarmService::class.java)
                .setAction(action)
                .putExtra(AlarmReceiver.EXTRA_ALARM_ID, alarmId)
            context.startService(intent)
        }
    }
}
