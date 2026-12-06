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
