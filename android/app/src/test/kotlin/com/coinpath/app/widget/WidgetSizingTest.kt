package com.coinpath.app.widget

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class WidgetSizingTest {

    @Test fun scaleIsOneAtTheDesignSize() {
        assertEquals(1f, WidgetSizing.scale(250f, 166f, 250f, 166f, 0.9f, 1.3f), 0f)
    }

    @Test fun scaleIgnoresMissingSizes() {
        assertEquals(1f, WidgetSizing.scale(0f, 100f, 250f, 100f, 0.9f, 1.3f), 0f)
        assertEquals(1f, WidgetSizing.scale(250f, 0f, 250f, 100f, 0.9f, 1.3f), 0f)
    }

    @Test fun tighterAxisWinsAndResultIsClamped() {
        assertEquals(1.3f, WidgetSizing.scale(900f, 900f, 250f, 166f, 0.9f, 1.3f), 0f)
        assertEquals(0.9f, WidgetSizing.scale(50f, 50f, 250f, 166f, 0.9f, 1.3f), 0f)
        // wide but short: height decides
        assertEquals(1.0f, WidgetSizing.scale(900f, 166f, 250f, 166f, 0.9f, 1.3f), 0f)
    }

    @Test fun overviewNeverShrinksBelowFloorAndGrowsWithSpace() {
        val small = WidgetSizing.overviewScale(250f, 110f, true, false, true, false, false)
        val tall = WidgetSizing.overviewScale(320f, 240f, false, false, false, true, false)
        assertTrue(small in 0.9f..1.3f)
        assertTrue(tall > small)
    }

    @Test fun budgetRowsAreBoundedAndMonotonic() {
        var last = 0
        for (h in 40..400 step 5) {
            val rows = WidgetSizing.budgetRowsThatFit(h.toFloat())
            assertTrue(rows in 1..3)
            assertTrue("rows must not drop as height grows", rows >= last)
            last = rows
        }
    }

    @Test fun quickAddCircleNeverExceedsItsCellOrTheHeight() {
        for (w in 180..700 step 20) for (h in 40..200 step 10) for (fs in listOf(1f, 1.3f, 2f)) {
            val p = WidgetSizing.quickAdd(w.toFloat(), h.toFloat(), fs)
            assertTrue(p.circleDp in 28f..64f)
            assertEquals(p.circleDp / 2f, p.iconDp, 0f)
            val pad = if (p.labels) 12f else 16f
            val cell = (w - pad) / 4f
            // The 28dp floor is the only way a circle may exceed a cell (below the widget's min resize size).
            assertTrue("w=$w h=$h", p.circleDp <= cell || p.circleDp == 28f)
            if (!p.labels && h >= 40) assertTrue("w=$w h=$h", p.circleDp <= h - 12f || p.circleDp == 28f)
        }
    }

    @Test fun quickAddKeepsLabelsOnlyWhenCirclesStayTappable() {
        assertFalse(WidgetSizing.quickAdd(320f, 70f, 1f).labels)
        assertTrue(WidgetSizing.quickAdd(320f, 107f, 1f).labels)
        assertTrue(WidgetSizing.quickAdd(320f, 107f, 1f).circleDp >= 48f)
        // a narrow widget cannot fit labels however tall it is
        assertFalse(WidgetSizing.quickAdd(180f, 200f, 1f).labels)
    }

    @Test fun quickAddLabelsNeverGetSmallerWhenTheWidgetGrowsTaller() {
        var wasLabelled = false
        for (h in 40..200 step 2) {
            val labelled = WidgetSizing.quickAdd(320f, h.toFloat(), 1f).labels
            if (wasLabelled) assertTrue("labels flickered off at h=$h", labelled)
            wasLabelled = labelled
        }
    }
}
