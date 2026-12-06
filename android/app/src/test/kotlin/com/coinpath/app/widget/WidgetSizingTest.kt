package com.coinpath.app.widget

import com.coinpath.app.widget.WidgetSizing.QuickAddMode
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class WidgetSizingTest {

    // ---- scale ----------------------------------------------------------------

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
        assertEquals(1.0f, WidgetSizing.scale(900f, 166f, 250f, 166f, 0.9f, 1.3f), 0f)
    }

    // ---- text fit -------------------------------------------------------------

    @Test fun amountsShrinkToFitInsteadOfBeingCut() {
        val width = 100f
        val sp = WidgetSizing.fitSp("RM12,345.67", 17f, width)
        assertTrue(sp < 17f && sp >= 11f)
        // a short amount keeps the full size
        assertEquals(17f, WidgetSizing.fitSp("RM5", 17f, width), 0f)
        // never below the floor, never above the ceiling
        assertEquals(11f, WidgetSizing.fitSp("RM123,456,789.00", 17f, 40f), 0f)
        assertEquals(17f, WidgetSizing.fitSp("", 17f, width), 0f)
    }

    @Test fun longerTextNeverGetsABiggerSize() {
        var last = 99f
        var text = ""
        repeat(14) {
            text += "8"
            val sp = WidgetSizing.fitSp(text, 30f, 120f)
            assertTrue(sp <= last)
            last = sp
        }
    }

    // ---- overview -------------------------------------------------------------

    @Test fun overviewScaleStaysInRangeAndGrowsWithSpace() {
        val small = WidgetSizing.overviewScale(250f, 110f, true, false, true, false, false)
        val tall = WidgetSizing.overviewScale(420f, 330f, false, false, false, true, false)
        assertTrue(small in 0.9f..1.5f)
        assertTrue(tall > small)
        assertTrue(tall <= 1.5f)
    }

    @Test fun overviewPillTextWidthNarrowsWithThePillsAndGrowsWithTheWidget() {
        val two = WidgetSizing.overviewPillTextWidth(320f, false, false, 1f)
        val one = WidgetSizing.overviewPillTextWidth(320f, false, true, 1f)
        assertTrue(one > two)
        assertTrue(WidgetSizing.overviewPillTextWidth(400f, false, false, 1f) > two)
        assertTrue(WidgetSizing.overviewPillTextWidth(320f, true, false, 1f) > 0f)
    }

    // ---- budgets --------------------------------------------------------------

    @Test fun budgetsShowAsManyRowsAsFitNotAFixedNumber() {
        val short = WidgetSizing.budgetsPlan(320f, 110f, 12)
        val tall = WidgetSizing.budgetsPlan(320f, 450f, 12)
        assertEquals(1, short.rows)
        assertTrue("a tall widget shows more than three", tall.rows > 3)
        assertTrue(tall.rows <= 12)
    }

    @Test fun budgetRowsNeverExceedWhatExistsAndGrowWithHeight() {
        var last = 0
        for (h in 40..600 step 5) {
            val p = WidgetSizing.budgetsPlan(320f, h.toFloat(), 7)
            assertTrue(p.rows in 1..7)
            assertTrue("rows must not drop as height grows (h=$h)", p.rows >= last)
            last = p.rows
        }
        assertEquals(0, WidgetSizing.budgetsPlan(320f, 300f, 0).rows)
    }

    @Test fun budgetRowsNeverOverflowTheWidget() {
        // The regression behind a clipped last row: whatever the size and however many
        // budgets exist, the planned content must fit the height the launcher reports.
        for (w in listOf(180f, 250f, 320f, 420f, 700f)) for (h in 100..700 step 3) for (n in 1..12) {
            val p = WidgetSizing.budgetsPlan(w, h.toFloat(), n)
            val used = WidgetSizing.budgetsUsedHeight(p)
            assertTrue("w=$w h=$h n=$n used=$used", used <= h.toFloat())
        }
    }

    @Test fun oneBudgetInATallWidgetIsCentredAndLargerNotStretched() {
        val p = WidgetSizing.budgetsPlan(320f, 480f, 1)
        assertEquals(1, p.rows)
        assertTrue(p.scale > 1f)
        // Padding is capped, so the row does not balloon to fill the whole card
        // (the layout centres the group in the leftover space).
        assertTrue(p.rowPadDp <= 40f)
    }

    @Test fun rowsThatExactlyFillTheHeightGetNoNegativePadding() {
        for (h in 90..500 step 7) for (n in 1..6) {
            val p = WidgetSizing.budgetsPlan(300f, h.toFloat(), n)
            assertTrue(p.rowPadDp in 0f..40f)
            assertTrue(p.scale in 0.9f..1.4f)
        }
    }

    // ---- quick add ------------------------------------------------------------

    @Test fun quickAddCircleNeverExceedsItsCellOrTheHeight() {
        for (w in 180..700 step 20) for (h in 40..500 step 10) for (fs in listOf(1f, 1.3f, 2f)) {
            val p = WidgetSizing.quickAdd(w.toFloat(), h.toFloat(), fs)
            assertTrue(p.circleDp in 28f..88f)
            assertEquals(p.circleDp / 2f, p.iconDp, 0f)
            val (cols, padH) = when (p.mode) {
                QuickAddMode.ROW_LABELLED -> 4 to 12f
                QuickAddMode.ROW_COMPACT -> 4 to 16f
                QuickAddMode.GRID -> 2 to 16f
            }
            val cell = (w - padH) / cols
            // The 28dp floor is the only way a circle may exceed a cell (below the widget's min resize size).
            assertTrue("w=$w h=$h ${p.mode}", p.circleDp <= cell || p.circleDp == 28f)
            if (p.mode == QuickAddMode.ROW_COMPACT) {
                assertTrue("w=$w h=$h", p.circleDp <= h - 12f || p.circleDp == 28f)
            }
            if (p.mode == QuickAddMode.GRID) {
                assertTrue("grid needs tappable circles", p.circleDp >= 48f)
                assertTrue("w=$w h=$h", 2 * p.circleDp <= h - 16f)
            }
        }
    }

    @Test fun shortWidgetsUseARowAndTallOnesUseTheGrid() {
        assertEquals(QuickAddMode.ROW_COMPACT, WidgetSizing.quickAdd(320f, 70f, 1f).mode)
        assertEquals(QuickAddMode.ROW_LABELLED, WidgetSizing.quickAdd(320f, 107f, 1f).mode)
        assertEquals(QuickAddMode.GRID, WidgetSizing.quickAdd(320f, 300f, 1f).mode)
        // a wide tablet widget stays a row: a grid would not make the buttons bigger
        assertEquals(QuickAddMode.ROW_LABELLED, WidgetSizing.quickAdd(700f, 300f, 1f).mode)
        // a narrow tall widget: four across would be tiny, so the grid
        assertEquals(QuickAddMode.GRID, WidgetSizing.quickAdd(180f, 400f, 1f).mode)
    }

    @Test fun gridButtonsAreBiggerThanTheRowTheyReplace() {
        for (h in 100..600 step 10) {
            val p = WidgetSizing.quickAdd(320f, h.toFloat(), 1f)
            if (p.mode == QuickAddMode.GRID) assertTrue("h=$h", p.circleDp >= 48f)
        }
    }

    @Test fun quickAddNeverFlipsBackWhenTheWidgetGrowsTaller() {
        // Once the labels / the grid are in, making the widget taller must not take them away.
        for (w in listOf(180f, 250f, 320f, 420f, 700f)) {
            var seenLabels = false
            var seenGrid = false
            for (h in 40..600 step 2) {
                val p = WidgetSizing.quickAdd(w, h.toFloat(), 1f)
                if (seenGrid) assertEquals("grid lost at w=$w h=$h", QuickAddMode.GRID, p.mode)
                if (seenLabels) assertTrue("labels lost at w=$w h=$h", p.labels)
                seenLabels = seenLabels || p.labels
                seenGrid = seenGrid || p.mode == QuickAddMode.GRID
            }
        }
    }

    @Test fun quickAddKeepsLabelsOnlyWhenCirclesStayTappable() {
        assertFalse(WidgetSizing.quickAdd(320f, 70f, 1f).labels)
        assertTrue(WidgetSizing.quickAdd(320f, 107f, 1f).circleDp >= 48f)
        // a narrow, short widget cannot fit labels
        assertFalse(WidgetSizing.quickAdd(180f, 90f, 1f).labels)
    }

    @Test fun legacyGridNeedsRoomForTwoFixedSizeRows() {
        assertFalse(WidgetSizing.quickAddLegacyGrid(150f, 320f))
        assertTrue(WidgetSizing.quickAddLegacyGrid(200f, 320f))
        assertFalse(WidgetSizing.quickAddLegacyGrid(200f, 120f))
    }

    // ---- the sizes handed to the launcher (Android 12+) -----------------------

    /** What the launcher does: the largest entry that fits the real size. */
    private fun pick(widths: FloatArray, heights: FloatArray, w: Float, h: Float): Pair<Float, Float> {
        val pw = widths.filter { it <= w }.maxOrNull() ?: widths.min()
        val ph = heights.filter { it <= h }.maxOrNull() ?: heights.min()
        return pw to ph
    }

    @Test fun sizeListsRespectTheSystemLimitAndTheWidgetMinimums() {
        val all = listOf(
            Triple(WidgetSizing.QUICK_ADD_WIDTHS, WidgetSizing.QUICK_ADD_HEIGHTS, 180f to 40f),
            Triple(WidgetSizing.BUDGETS_WIDTHS, WidgetSizing.BUDGETS_HEIGHTS, 180f to 110f),
            Triple(WidgetSizing.OVERVIEW_WIDTHS, WidgetSizing.OVERVIEW_HEIGHTS, 110f to 110f),
        )
        for ((w, h, min) in all) {
            assertTrue("at most 16 sizes", w.size * h.size <= 16)
            assertEquals("starts at the minimum resize width", min.first, w.min(), 0f)
            assertEquals("starts at the minimum resize height", min.second, h.min(), 0f)
            assertTrue(w.toList() == w.sorted() && h.toList() == h.sorted())
        }
    }

    @Test fun aTallQuickAddWidgetBecomesTheGridEvenIfNobodyToldTheProvider() {
        // About a 4 x 4 on a phone, and a taller one.
        for (h in listOf(300f, 415f, 520f)) {
            val (w, ph) = pick(WidgetSizing.QUICK_ADD_WIDTHS, WidgetSizing.QUICK_ADD_HEIGHTS, 322f, h)
            assertEquals("h=$h", QuickAddMode.GRID, WidgetSizing.quickAdd(w, ph, 1f).mode)
        }
        // A one-row widget stays a row.
        val (w1, h1) = pick(WidgetSizing.QUICK_ADD_WIDTHS, WidgetSizing.QUICK_ADD_HEIGHTS, 322f, 107f)
        assertEquals(QuickAddMode.ROW_LABELLED, WidgetSizing.quickAdd(w1, h1, 1f).mode)
    }

    @Test fun budgetsAlwaysFitTheRealHeightWhicheverSizeIsPicked() {
        for (realW in 180..500 step 20) for (realH in 110..700 step 3) for (n in 1..12) {
            val (w, h) = pick(WidgetSizing.BUDGETS_WIDTHS, WidgetSizing.BUDGETS_HEIGHTS, realW.toFloat(), realH.toFloat())
            val p = WidgetSizing.budgetsPlan(w, h, n)
            assertTrue("real=${realW}x$realH n=$n", WidgetSizing.budgetsUsedHeight(p) <= realH)
        }
    }

    @Test fun budgetsShowThreeRowsFromAbout190dpAndMoreAsItGrows() {
        fun rows(realH: Float) = pick(WidgetSizing.BUDGETS_WIDTHS, WidgetSizing.BUDGETS_HEIGHTS, 322f, realH)
            .let { (w, h) -> WidgetSizing.budgetsPlan(w, h, 12).rows }
        assertEquals(2, rows(160f))
        assertEquals(3, rows(200f))
        assertEquals(5, rows(300f))
        assertEquals(8, rows(480f))
    }
}
