package com.coinpath.app.capture

import org.junit.Assert.assertEquals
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
    fun previewsAnUndecidedAppOnlyOnce() {
        assertEquals(CaptureAction.PREVIEW, CapturePolicy.actionFor(AppState.PENDING, false))
        assertEquals(CaptureAction.DROP, CapturePolicy.actionFor(AppState.PENDING, true))
        assertEquals(CaptureAction.QUEUE, CapturePolicy.actionFor(AppState.ALLOWED, true))
        assertEquals(CaptureAction.DROP, CapturePolicy.actionFor(AppState.IGNORED, false))
    }
}
