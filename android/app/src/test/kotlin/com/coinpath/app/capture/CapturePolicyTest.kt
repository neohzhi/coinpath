package com.coinpath.app.capture

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class CapturePolicyTest {
    @Test
    fun readsSavedAndOlderEntries() {
        assertEquals(AppState.IGNORED, CapturePolicy.stateOf("ignored", true))
        assertEquals(AppState.ALLOWED, CapturePolicy.stateOf("", true))
        assertEquals(AppState.IGNORED, CapturePolicy.stateOf("", false))
        assertEquals(AppState.PENDING, CapturePolicy.stateOf("", null))
    }

    @Test
    fun catchesUpOnlyRecentNotificationsPostedAfterConsent() {
        val day = 24L * 60 * 60 * 1000
        val now = 10 * day
        val since = now - 2 * day
        assertTrue(CapturePolicy.canCatchUp(now - 1, now - 1, since, now))
        assertTrue(CapturePolicy.canCatchUp(now - day, now - day, since, now))
        // Too old for the duplicate check, even if re-posted just now.
        assertFalse(CapturePolicy.canCatchUp(now, now - day - 1, since, now))
        // Posted before consent or the last clear.
        assertFalse(CapturePolicy.canCatchUp(now - 100, now - 100, now - 99, now))
    }

    @Test
    fun readsPaymentCategoriesButNotMessagesOrMarketing() {
        for (category in listOf("alarm", "reminder", "err", "status")) {
            assertFalse(category in CapturePolicy.IGNORED_CATEGORIES)
        }
        for (category in listOf("msg", "email", "call", "social", "promo", "recommendation")) {
            assertTrue(category in CapturePolicy.IGNORED_CATEGORIES)
        }
    }

    @Test
    fun previewsAnUndecidedAppOnlyOnce() {
        assertEquals(CaptureAction.PREVIEW, CapturePolicy.actionFor(AppState.PENDING, false))
        assertEquals(CaptureAction.DROP, CapturePolicy.actionFor(AppState.PENDING, true))
        assertEquals(CaptureAction.QUEUE, CapturePolicy.actionFor(AppState.ALLOWED, true))
        assertEquals(CaptureAction.DROP, CapturePolicy.actionFor(AppState.IGNORED, false))
    }
}
