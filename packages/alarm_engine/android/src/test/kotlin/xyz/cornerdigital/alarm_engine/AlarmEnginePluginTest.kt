package xyz.cornerdigital.alarm_engine

import kotlin.test.Test
import kotlin.test.assertFalse
import kotlin.test.assertTrue

/*
 * Run with `./gradlew testDebugUnitTest` from `example/android/`, or from Android Studio.
 */
internal class AlarmEnginePluginTest {
    @Test
    fun oemPolicy_flagsKnownAggressiveBrands_caseInsensitive() {
        assertTrue(OemBatteryPolicy.isAggressive("samsung"))
        assertTrue(OemBatteryPolicy.isAggressive("Xiaomi"))
        assertTrue(OemBatteryPolicy.isAggressive(" OnePlus "))
    }

    @Test
    fun oemPolicy_ignoresStockAndUnknownBrands() {
        assertFalse(OemBatteryPolicy.isAggressive("Google"))
        assertFalse(OemBatteryPolicy.isAggressive(""))
        assertFalse(OemBatteryPolicy.isAggressive(null))
    }
}

internal class NextRingTest {
    private val london = java.time.ZoneId.of("Europe/London")

    private fun at(y: Int, m: Int, d: Int, h: Int, min: Int = 0) =
        java.time.ZonedDateTime.of(y, m, d, h, min, 0, 0, london)

    @Test
    fun rollsToTomorrowWhenTimeHasPassed() {
        val next = NextRing.after(7, 0, emptySet(), at(2026, 12, 6, 7, 0))
        kotlin.test.assertEquals(at(2026, 12, 7, 7, 0), next)
    }

    @Test
    fun weekdaysSkipTheWeekend() {
        val next = NextRing.after(6, 30, setOf(1, 2, 3, 4, 5), at(2026, 12, 4, 8)) // Friday
        kotlin.test.assertEquals(java.time.DayOfWeek.MONDAY, next.dayOfWeek)
    }

    @Test
    fun springForwardGapRingsAnHourLater() {
        val next = NextRing.after(1, 30, emptySet(), at(2026, 3, 28, 12))
        kotlin.test.assertEquals(java.time.Instant.parse("2026-03-29T01:30:00Z"), next.toInstant())
    }

    @Test
    fun fallBackOverlapRingsTheFirstTime() {
        val next = NextRing.after(1, 30, emptySet(), at(2026, 10, 24, 12))
        kotlin.test.assertEquals(java.time.Instant.parse("2026-10-25T00:30:00Z"), next.toInstant())
    }
}
