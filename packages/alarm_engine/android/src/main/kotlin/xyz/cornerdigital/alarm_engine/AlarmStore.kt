package xyz.cornerdigital.alarm_engine

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject

/**
 * Native copy of every scheduled alarm, so alarms survive reboots, app
 * updates and time changes without Flutter running.
 */
class AlarmStore(context: Context) {
    private val prefs = context.applicationContext
        .getSharedPreferences("alarm_engine_store", Context.MODE_PRIVATE)

    data class Entry(
        val spec: AlarmSpec,
        /** Epoch ms of the next main ring (or snoozed ring). */
        val nextRingAt: Long,
        /** Epoch ms the current occurrence was originally due. */
        val occurrenceAt: Long,
        val snoozesUsed: Int,
        val isTest: Boolean = false,
    )

    fun all(): List<Entry> = prefs.all.keys
        .filter { it.startsWith(PREFIX) }
        .mapNotNull { get(it.removePrefix(PREFIX).toLong()) }

    fun get(alarmId: Long): Entry? {
        val raw = prefs.getString(PREFIX + alarmId, null) ?: return null
        return try {
            decode(JSONObject(raw))
        } catch (e: Exception) {
            null
        }
    }

    fun put(entry: Entry) {
        prefs.edit().putString(PREFIX + entry.spec.alarmId, encode(entry).toString()).commit()
    }

    fun remove(alarmId: Long) {
        prefs.edit().remove(PREFIX + alarmId).commit()
    }

    private fun encode(e: Entry): JSONObject = JSONObject().apply {
        val s = e.spec
        put("alarmId", s.alarmId)
        put("label", s.label)
        put("hour", s.hour)
        put("minute", s.minute)
        put("weekdays", JSONArray(s.weekdays))
        put("challengeType", s.challengeType)
        put("challengeDifficulty", s.challengeDifficulty)
        put("snoozeMinutes", s.snoozeMinutes)
        put("maxSnoozes", s.maxSnoozes)
        put("backupIntervalMinutes", s.backupIntervalMinutes)
        put("backupCount", s.backupCount)
        put("stages", JSONArray(s.stages.map { st ->
            JSONObject().apply {
                put("name", st.name)
                put("startAfterSeconds", st.startAfterSeconds)
                put("soundId", st.soundId)
                put("startVolume", st.startVolume)
                put("endVolume", st.endVolume)
                put("rampSeconds", st.rampSeconds)
                put("vibrationLevel", st.vibrationLevel)
                put("torch", st.torch)
                put("screenFlash", st.screenFlash)
                put("spokenMessage", st.spokenMessage ?: JSONObject.NULL)
                put("requiresChallenge", st.requiresChallenge)
            }
        }))
        put("nextRingAt", e.nextRingAt)
        put("occurrenceAt", e.occurrenceAt)
        put("snoozesUsed", e.snoozesUsed)
        put("isTest", e.isTest)
    }

    private fun decode(o: JSONObject): Entry {
        val weekdays = o.getJSONArray("weekdays").let { a -> (0 until a.length()).map { a.getLong(it) } }
        val stagesJson = o.getJSONArray("stages")
        val stages = (0 until stagesJson.length()).map { i ->
            val st = stagesJson.getJSONObject(i)
            NativeStage(
                name = st.getString("name"),
                startAfterSeconds = st.getLong("startAfterSeconds"),
                soundId = st.getString("soundId"),
                startVolume = st.getDouble("startVolume"),
                endVolume = st.getDouble("endVolume"),
                rampSeconds = st.getLong("rampSeconds"),
                vibrationLevel = st.getLong("vibrationLevel"),
                torch = st.getBoolean("torch"),
                screenFlash = st.getBoolean("screenFlash"),
                spokenMessage = if (st.isNull("spokenMessage")) null else st.getString("spokenMessage"),
                requiresChallenge = st.getBoolean("requiresChallenge"),
            )
        }
        val spec = AlarmSpec(
            alarmId = o.getLong("alarmId"),
            label = o.getString("label"),
            hour = o.getLong("hour"),
            minute = o.getLong("minute"),
            weekdays = weekdays,
            stages = stages,
            challengeType = o.getString("challengeType"),
            challengeDifficulty = o.getLong("challengeDifficulty"),
            snoozeMinutes = o.getLong("snoozeMinutes"),
            maxSnoozes = o.getLong("maxSnoozes"),
            backupIntervalMinutes = o.getLong("backupIntervalMinutes"),
            backupCount = o.getLong("backupCount"),
        )
        return Entry(
            spec = spec,
            nextRingAt = o.getLong("nextRingAt"),
            occurrenceAt = o.getLong("occurrenceAt"),
            snoozesUsed = o.getInt("snoozesUsed"),
            isTest = o.optBoolean("isTest", false),
        )
    }

    companion object {
        private const val PREFIX = "alarm_"
    }
}
