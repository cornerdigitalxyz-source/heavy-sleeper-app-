package xyz.cornerdigital.alarm_engine

import java.time.LocalTime
import java.time.ZonedDateTime

/**
 * Next ring time for a wall-clock alarm, matching the Dart AlarmRule rules:
 * a time inside a daylight-saving gap rings the gap length later, and a time
 * that occurs twice rings the first time. java.time's ZonedDateTime.of
 * already behaves exactly this way.
 */
object NextRing {
    fun after(hour: Int, minute: Int, weekdays: Set<Int>, from: ZonedDateTime): ZonedDateTime {
        for (offset in 0..7L) {
            val date = from.toLocalDate().plusDays(offset)
            if (weekdays.isNotEmpty() && date.dayOfWeek.value !in weekdays) continue
            val candidate = ZonedDateTime.of(date, LocalTime.of(hour, minute), from.zone)
            if (candidate.isAfter(from)) return candidate
        }
        throw IllegalStateException("No occurrence within 8 days")
    }
}
