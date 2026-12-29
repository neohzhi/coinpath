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

    /** Height the label needs: the same rule the layouts use (line height 1.25 x text size, plus the 4dp gap). */
    private fun labelPx(p: WidgetSizing.QuickAddPlan, fs: Float) = kotlin.math.ceil(p.labelSp * fs * 1.25f) + 4f

    @Test fun quickAddCircleNeverExceedsItsCellOrTheHeight() {
        for (w in 110..700 step 10) for (h in 40..500 step 10) for (fs in listOf(1f, 1.3f, 2f)) {
            val p = WidgetSizing.quickAdd(w.toFloat(), h.toFloat(), fs)
            assertTrue(p.circleDp in 28f..72f)
            val (cols, padH) = when (p.mode) {
                QuickAddMode.ROW_LABELLED -> 4 to 12f
                QuickAddMode.ROW_COMPACT -> 4 to 16f
                QuickAddMode.PAIR -> 2 to 16f
                QuickAddMode.GRID -> 2 to 16f
            }
            val cell = (w - padH) / cols
            // The 28dp floor is the only way a circle may exceed a cell (below the widget's min resize size).
            assertTrue("w=$w h=$h ${p.mode}", p.circleDp <= cell || p.circleDp == 28f)
            if (!p.labels && p.mode != QuickAddMode.GRID) {
                assertTrue("w=$w h=$h", p.circleDp <= h - 12f || p.circleDp == 28f)
            }
            if (p.mode == QuickAddMode.GRID) {
                assertTrue("grid circles stay usable", p.circleDp >= 36f)
            }
            // The guarantee behind "labels are never cut off": button + label always fit the height.
            if (p.labels) {
                val need = if (p.mode == QuickAddMode.GRID) 2 * (p.circleDp + labelPx(p, fs)) + 16f
                else p.circleDp + labelPx(p, fs) + 12f
                assertTrue("labels would be clipped: w=$w h=$h fs=$fs ${p.mode} c=${p.circleDp} need=$need", need <= h)
            }
        }
    }

    @Test fun everyArrangementShowsItsLabelsWheneverTheyFit() {
        // a row, a Pixel's 2 x 1, a Samsung 2 x 1, a grid: all with text
        for ((w, h) in listOf(320f to 70f, 322f to 95f, 146f to 70f, 211f to 124f, 211f to 261f, 300f to 150f, 188f to 74f)) {
            assertTrue("labels expected at ${w}x$h", WidgetSizing.quickAdd(w, h, 1f).labels)
        }
        // only a widget too short for a button AND its text goes icons-only
        assertFalse(WidgetSizing.quickAdd(320f, 48f, 1f).labels)
    }

    @Test fun tallWidgetsCentreTheirButtonsAndShortOnesFillTheSpace() {
        // a Pixel 4 x 3 / 4 x 4 and a Samsung 4 x 1 have spare height beyond a full-size button + label
        for ((w, h) in listOf(310f to 218f, 310f to 292f, 334f to 317f, 211f to 261f, 436f to 124f, 436f to 261f)) {
            assertTrue("roomy expected at ${w}x$h", WidgetSizing.quickAdd(w, h, 1f).roomy)
        }
        // short widgets (one row on a Pixel, a 2 x 1, a 4 x 2 at default display size) have none to spare
        for ((w, h) in listOf(310f to 70f, 146f to 70f, 310f to 144f, 158f to 95f, 332f to 95f)) {
            assertFalse("not roomy at ${w}x$h", WidgetSizing.quickAdd(w, h, 1f).roomy)
        }
        // icons-only widgets are never "roomy": their single image already centres itself
        assertFalse(WidgetSizing.quickAdd(320f, 48f, 1f).roomy)
    }

    @Test fun aRoomyCellAlwaysHasHeightForAFullButtonPlusItsLabel() {
        // The tall layouts draw the button at min(72dp, cell width) and the label under it, centred: that
        // must always fit the cell, at every size and font scale.
        for (w in 110..700 step 10) for (h in 40..600 step 10) for (fs in listOf(1f, 1.3f, 2f)) {
            val p = WidgetSizing.quickAdd(w.toFloat(), h.toFloat(), fs)
            if (!p.roomy) continue
            assertTrue("labels expected when roomy", p.labels)
            val (cols, rows, padH) = when (p.mode) {
                QuickAddMode.GRID -> Triple(2, 2, 16f)
                QuickAddMode.PAIR -> Triple(2, 1, 16f)
                else -> Triple(4, 1, 12f)
            }
            val cellW = (w - padH) / cols
            val cellH = (h - 12f) / rows
            val button = minOf(72f, cellW)
            val label = kotlin.math.ceil(p.labelSp * fs * 1.25f) + 4f
            assertTrue("tall layout would clip: w=$w h=$h fs=$fs ${p.mode} need=${button + label} cell=$cellH", button + label <= cellH)
        }
    }

    @Test fun bigWidgetsGetTheSameButtonSize() {
        // a Pixel's 4 x 3 and 4 x 4 (and anything taller) have identical buttons: the size stops growing
        val c = listOf(218f, 250f, 292f, 400f, 600f).map { WidgetSizing.quickAdd(310f, it, 1f).circleDp }
        assertTrue("circles $c", c.all { it == c.first() })
    }

    @Test fun buttonsNeverShrinkWhenAGridGetsTaller() {
        for (w in listOf(146f, 211f, 260f, 310f, 436f)) {
            var last = 0f
            for (h in 100..700 step 4) {
                val p = WidgetSizing.quickAdd(w, h.toFloat(), 1f)
                if (p.mode != QuickAddMode.GRID) continue
                assertTrue("shrank at w=$w h=$h: ${p.circleDp} < $last", p.circleDp >= last)
                last = p.circleDp
            }
        }
    }

    @Test fun shortWidgetsUseARowAndFromAboutFourByTwoUpTheGrid() {
        assertEquals(QuickAddMode.ROW_LABELLED, WidgetSizing.quickAdd(320f, 70f, 1f).mode)   // labels even at one row
        assertEquals(QuickAddMode.ROW_COMPACT, WidgetSizing.quickAdd(320f, 48f, 1f).mode)    // too short for text
        assertEquals(QuickAddMode.ROW_LABELLED, WidgetSizing.quickAdd(320f, 107f, 1f).mode)
        assertEquals(QuickAddMode.GRID, WidgetSizing.quickAdd(320f, 200f, 1f).mode)   // a 4 x 2
        assertEquals(QuickAddMode.GRID, WidgetSizing.quickAdd(320f, 300f, 1f).mode)
        // a wide tablet widget stays a row until it is much taller
        assertEquals(QuickAddMode.ROW_LABELLED, WidgetSizing.quickAdd(700f, 200f, 1f).mode)
        // a narrow tall widget: four across would be tiny, so the grid
        assertEquals(QuickAddMode.GRID, WidgetSizing.quickAdd(180f, 400f, 1f).mode)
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

    @Test fun labelsKeepAUsableButtonNextToThem() {
        val row = WidgetSizing.quickAdd(320f, 70f, 1f)
        assertTrue(row.labels)
        assertTrue(row.circleDp >= 36f)
        assertTrue(WidgetSizing.quickAdd(320f, 107f, 1f).circleDp >= 48f)
        // a 2 x 1 has labels too, with a button that fits its height
        val pair = WidgetSizing.quickAdd(170f, 70f, 1f)
        assertEquals(QuickAddMode.PAIR, pair.mode)
        assertTrue(pair.labels)
    }


    // ---- the sizes handed to the launcher (Android 12+) -----------------------
    // pickSize is Android's own rule (RemoteViews.findBestFitLayout): the fitting
    // layout NEAREST to the real size, not the largest one.

    @Test fun sizeListsRespectTheSystemLimitAndTheWidgetMinimums() {
        val all = listOf(
            Triple(WidgetSizing.QUICK_ADD_SIZES, 110f, 40f),
            Triple(WidgetSizing.BUDGETS_SIZES, 110f, 60f),
            Triple(WidgetSizing.OVERVIEW_SIZES, 110f, 60f),
        )
        for ((sizes, minW, minH) in all) {
            assertTrue("at most 16 sizes", sizes.size <= 16)
            assertEquals("distinct sizes", sizes.size, sizes.toSet().size)
            assertEquals("starts at the minimum resize width", minW, sizes.minOf { it.first }, 0f)
            assertEquals("starts at the minimum resize height", minH, sizes.minOf { it.second }, 0f)
        }
    }

    @Test fun pickSizeNeverChoosesALayoutBiggerThanTheWidget() {
        for (w in 180..500 step 7) for (h in 40..600 step 7) {
            for (sizes in listOf(WidgetSizing.QUICK_ADD_SIZES, WidgetSizing.BUDGETS_SIZES)) {
                val (pw, ph) = WidgetSizing.pickSize(sizes, w.toFloat(), h.toFloat())
                val fits = pw <= w + 1f && ph <= h + 1f
                val smallest = sizes.minByOrNull { it.first * it.second }!!
                assertTrue("w=$w h=$h picked $pw x $ph", fits || (pw to ph) == smallest)
            }
        }
    }

    private fun modeFor(w: Float, h: Float, fs: Float): QuickAddMode {
        val (pw, ph) = WidgetSizing.pickSize(WidgetSizing.QUICK_ADD_SIZES, w, h)
        return WidgetSizing.quickAdd(pw, ph, fs).mode
    }

    @Test fun aFourByTwoBecomesTheGrid() {
        // A phone's 4 x 2 is roughly 300-360dp wide and 145-215dp tall.
        for (w in listOf(300f, 322f, 340f, 360f)) for (h in listOf(200f, 215f, 240f)) for (fs in listOf(1f, 1.15f, 1.3f, 1.5f, 2f)) {
            assertEquals("fs=$fs real=${w}x$h", QuickAddMode.GRID, modeFor(w, h, fs))
        }
        // the shorter 4 x 2s too, at normal and moderately large fonts
        for (w in listOf(310f, 322f, 340f)) for (h in listOf(146f, 160f, 175f)) for (fs in listOf(1f, 1.15f)) {
            assertEquals("fs=$fs real=${w}x$h", QuickAddMode.GRID, modeFor(w, h, fs))
        }
    }

    @Test fun aFourByThreeAndFourByFourStayTheGridAtEveryFontSize() {
        for (fs in listOf(1f, 1.15f, 1.3f, 1.5f, 2f)) for (w in listOf(300f, 322f, 340f)) for (h in listOf(290f, 308f, 360f, 416f, 520f, 640f)) {
            assertEquals("fs=$fs real=${w}x$h", QuickAddMode.GRID, modeFor(w, h, fs))
        }
    }

    @Test fun aWideButNotVeryTallFourByFourStillBecomesTheGrid() {
        // Some launchers report a 4 x 4 wider than it is tall (about 320 x 200..230).
        for (fs in listOf(1f, 1.15f, 1.3f)) for (w in listOf(300f, 322f, 340f)) for (h in listOf(180f, 200f, 210f, 225f, 250f)) {
            assertEquals("fs=$fs real=${w}x$h", QuickAddMode.GRID, modeFor(w, h, fs))
        }
    }

    /**
     * The button size the LAYOUT draws at the REAL widget size (not the size of the entry that picked the layout):
     * a button fills what is left of its cell after the label, up to 72dp; in a "roomy" (tall) layout it is
     * min(72dp, cell width) and the group is centred.
     */
    private fun visibleCircle(w: Float, h: Float, fs: Float = 1f, fixedListOnly: Boolean = true): Pair<WidgetSizing.QuickAddPlan, Float> {
        val sizes = if (fixedListOnly) WidgetSizing.QUICK_ADD_SIZES else WidgetSizing.withExactSizes(WidgetSizing.QUICK_ADD_SIZES, listOf(w to h))
        val (pw, ph) = WidgetSizing.pickSize(sizes, Math.round(w).toFloat(), Math.round(h).toFloat())
        val p = WidgetSizing.quickAdd(pw, ph, fs)
        val (cols, rows, padH) = when (p.mode) {
            QuickAddMode.GRID -> Triple(2, 2, 16f)
            QuickAddMode.PAIR -> Triple(2, 1, 16f)
            QuickAddMode.ROW_LABELLED -> Triple(4, 1, 12f)
            QuickAddMode.ROW_COMPACT -> Triple(4, 1, 16f)
        }
        val cellW = (w - padH) / cols
        val cellH = (h - 12f) / rows
        val label = if (p.labels) kotlin.math.ceil(p.labelSp * fs * 1.2f) + 4f else 0f
        return p to (if (p.roomy) minOf(72f, cellW) else minOf(72f, cellW, cellH - label))
    }

    @Test fun aTallWidgetGetsTheCentredLayoutWhateverItsHeight() {
        // Regression: a 4 x 4 (about 335 x 320dp) used to be planned from a 200dp-tall entry, so it was not
        // "roomy" and its buttons floated away from their labels. The list now has entries at and above the
        // height where the centred layout starts, so every taller widget gets it.
        for (w in listOf(247f, 310f, 334f, 436f)) for (h in listOf(222f, 240f, 292f, 320f, 400f, 600f)) {
            val (p, _) = visibleCircle(w, h)
            assertEquals("w=$w h=$h", QuickAddMode.GRID, p.mode)
            assertTrue("w=$w h=$h should be roomy", p.roomy)
        }
        // and it keeps the full-size button at every one of those heights
        for (w in listOf(310f, 334f, 436f)) for (h in listOf(222f, 320f, 600f)) assertEquals(72f, visibleCircle(w, h).second, 0f)
    }

    @Test fun gridButtonsGrowThenStopAtTheSameSizeOnEveryWidth() {
        for (w in listOf(247f, 310f, 334f, 436f)) {
            var last = 0f
            for (h in 140..600 step 4) {
                val (p, c) = visibleCircle(w, h.toFloat())
                if (p.mode != QuickAddMode.GRID) continue
                assertTrue("shrank at w=$w h=$h: $c < $last", c >= last - 2f)  // the label size steps between entries: up to ~1dp
                last = c
            }
            assertEquals("w=$w ends at the largest size", 72f, last, 0f)
        }
        // a 4 x 3 and a 4 x 4 are identical, and a 3 x 2 matches a 4 x 2 of the same height
        assertEquals(visibleCircle(310f, 218f).second, visibleCircle(310f, 292f).second, 0f)
        assertEquals(visibleCircle(247f, 206f).second, visibleCircle(334f, 206f).second, 6f)
    }

    @Test fun aSingleRowWidgetStaysARow() {
        for (fs in listOf(1f, 1.3f)) for (h in listOf(60f, 75f, 107f, 115f, 125f)) for (w in listOf(300f, 322f, 360f)) {
            assertTrue("fs=$fs real=${w}x$h", modeFor(w, h, fs) != QuickAddMode.GRID)
        }
    }

    // ---- quick add: real phone sizes ---------------------------------------------
    // Measured from screenshots. Samsung (about 2.25 px per dp): 2 x 1 = 211 x 124, 3 x 1 = 323 x 124,
    // 4 x 1 = 436 x 124, 2 x 2 = 211 x 261, 4 x 2 = 436 x 261. Pixel: 2 x 1 about 146 x 70,
    // 3 x 1 about 220 x 70, 4 x 1 about 300 x 70, 2 x 2 about 146 x 150, 4 x 2 about 300 x 150.

    private fun planFor(w: Float, h: Float) =
        WidgetSizing.pickSize(WidgetSizing.QUICK_ADD_SIZES, w, h).let { (pw, ph) -> WidgetSizing.quickAdd(pw, ph, 1f) }

    @Test fun aTwoByOneKeepsOnlyExpenseAndIncomeOnEveryPhone() {
        for ((w, h) in listOf(211f to 124f, 146f to 70f, 160f to 70f, 130f to 70f, 190f to 107f, 120f to 50f, 110f to 40f)) {
            assertEquals("real=${w}x$h", QuickAddMode.PAIR, planFor(w, h).mode)
        }
    }

    @Test fun aSamsungTwoByOneShowsLabelsAndALargeButton() {
        val p = planFor(211f, 124f)
        assertEquals(QuickAddMode.PAIR, p.mode)
        assertTrue(p.labels)
        assertTrue(p.circleDp >= 56f)
    }

    @Test fun aPixelTwoByOneShowsLabelsToo() {
        val p = planFor(146f, 70f)
        assertEquals(QuickAddMode.PAIR, p.mode)
        assertTrue(p.labels)
        assertTrue(p.circleDp >= 36f)
    }

    // Measured from Pixel screenshots at a large display size (about 2.9 px/dp): 2 x 1 = 158 x 95,
    // 4 x 1 = 332 x 95, 3 x 2 = 247 x 206, 4 x 2 = 334 x 206. A 4 x 2 once got much smaller buttons than a
    // 3 x 2 of the same height, because the nearest fixed size was a short one.
    @Test fun aWiderGridIsNotSmallerThanANarrowerOneOfTheSameHeightEvenFromTheFixedList() {
        val (narrow, nc) = visibleCircle(247f, 206f)
        val (wide, wc) = visibleCircle(334f, 206f)
        assertEquals(QuickAddMode.GRID, narrow.mode)
        assertEquals(QuickAddMode.GRID, wide.mode)
        assertTrue("4x2 $wc vs 3x2 $nc", wc >= 64f && nc >= 64f)
        assertEquals(nc, wc, 4f)
        // and across the whole range of heights, widths 247 / 334 / 436 stay within a few dp of each other
        for (h in 140..300 step 4) {
            val (pa, a) = visibleCircle(247f, h.toFloat()); val (pb, b) = visibleCircle(334f, h.toFloat()); val (pc, c) = visibleCircle(436f, h.toFloat())
            if (pa.mode == QuickAddMode.GRID && pb.mode == QuickAddMode.GRID) assertEquals("h=$h", a, b, 8f)
            if (pb.mode == QuickAddMode.GRID && pc.mode == QuickAddMode.GRID) assertEquals("h=$h", b, c, 8f)
        }
    }

    @Test fun thePixelLargeDisplayTwoByOneAndFourByOneKeepLabelsAndBigButtons() {
        val (pair, pc) = visibleCircle(158f, 95f)
        assertEquals(QuickAddMode.PAIR, pair.mode); assertTrue(pair.labels); assertTrue("pair $pc", pc >= 56f)
        val (row, rc) = visibleCircle(332f, 95f)
        assertEquals(QuickAddMode.ROW_LABELLED, row.mode); assertTrue(row.labels); assertTrue("row $rc", rc >= 56f)
    }

    @Test fun aThreeByOneAndAFourByOneKeepAllFourButtons() {
        for ((w, h) in listOf(323f to 124f, 436f to 124f, 220f to 70f, 300f to 70f, 322f to 95f, 240f to 70f)) {
            val m = planFor(w, h).mode
            assertTrue("real=${w}x$h $m", m == QuickAddMode.ROW_COMPACT || m == QuickAddMode.ROW_LABELLED)
        }
    }

    @Test fun aTwoByTwoIsAGridWithLargeButtons() {
        // Samsung 2 x 2: the buttons used to stay small because only a short narrow size existed.
        val samsung = planFor(211f, 261f)
        assertEquals(QuickAddMode.GRID, samsung.mode)
        assertTrue("samsung circle ${samsung.circleDp}", samsung.circleDp >= 70f)
        val pixel = planFor(146f, 150f)
        assertEquals(QuickAddMode.GRID, pixel.mode)
        assertTrue("pixel circle ${pixel.circleDp}", pixel.circleDp >= 40f)
        for ((w, h) in listOf(436f to 261f, 323f to 261f, 300f to 150f)) {
            assertEquals("real=${w}x$h", QuickAddMode.GRID, planFor(w, h).mode)
        }
    }

    // ---- quick add: any launcher grid, not one phone ------------------------------
    // (cell width, gap, cell height, gap, columns). The widget's size is n * cell - gap, for n up to the
    // number of columns. Samsung is measured; the others are plausible grids so the rules are checked on
    // shapes, not on one device.
    private val grids = listOf(
        listOf(112.5f, 14f, 137f, 13f, 4f), // Samsung, small screen zoom (measured)
        listOf(90f, 0f, 117f, 10f, 4f),     // Samsung, default zoom
        listOf(82f, 18f, 74f, 4f, 4f),      // Pixel, 4 columns
        listOf(66f, 10f, 80f, 6f, 5f),      // 5 columns, narrow phone
        listOf(88f, 14f, 100f, 8f, 4f),     // 4 columns, 393dp phone
        listOf(68f, 12f, 70f, 6f, 4f),      // small 320dp phone
        listOf(110f, 16f, 120f, 10f, 5f),   // tablet
    )

    /** What the launcher reports for the widget: its exact size joins the fixed list. */
    private fun exactPlan(w: Float, h: Float, fs: Float = 1f): WidgetSizing.QuickAddPlan {
        val sizes = WidgetSizing.withExactSizes(WidgetSizing.QUICK_ADD_SIZES, listOf(w to h))
        val (pw, ph) = WidgetSizing.pickSize(sizes, Math.round(w).toFloat(), Math.round(h).toFloat())
        return WidgetSizing.quickAdd(pw, ph, fs)
    }

    @Test fun onEveryLauncherGridTheShapeDecidesTheArrangement() {
        for (g in grids) for (m in 1..4) for (n in 2..g[4].toInt()) {
            val w = n * g[0] - g[1]
            val h = m * g[2] - g[3]
            val p = exactPlan(w, h)
            val msg = "grid=${g} ${n}x$m real=${w}x$h -> ${p.mode}"
            when {
                // two cells wide and one tall: Expense and Income only
                m == 1 && n == 2 -> assertEquals(msg, QuickAddMode.PAIR, p.mode)
                // three or more cells wide, one tall: all four buttons in a row
                m == 1 -> assertTrue(msg, p.mode == QuickAddMode.ROW_COMPACT || p.mode == QuickAddMode.ROW_LABELLED)
                // very wide and only two rows (a tablet-sized widget): a row may stay a row
                w > 480f && m == 2 -> assertTrue(msg, p.mode == QuickAddMode.GRID || p.mode == QuickAddMode.ROW_LABELLED)
                // otherwise two rows or more: the 2 x 2 grid (icons only when too narrow for labels)
                else -> assertEquals(msg, QuickAddMode.GRID, p.mode)
            }
        }
    }

    @Test fun buttonsNeverOverflowTheWidgetOnAnyGridOrFontSize() {
        for (g in grids) for (m in 1..4) for (n in 2..g[4].toInt()) for (fs in listOf(1f, 1.3f, 2f)) {
            val w = n * g[0] - g[1]
            val h = m * g[2] - g[3]
            val p = exactPlan(w, h, fs)
            val cols = if (p.mode == QuickAddMode.ROW_COMPACT || p.mode == QuickAddMode.ROW_LABELLED) 4 else 2
            assertTrue("width grid=$g ${n}x$m fs=$fs c=${p.circleDp}", cols * p.circleDp <= w - 8f || p.circleDp == 28f)
            val need = when {
                p.labels && p.mode == QuickAddMode.GRID -> 2 * (p.circleDp + labelPx(p, fs)) + 16f
                p.labels -> p.circleDp + labelPx(p, fs) + 12f
                else -> p.circleDp + 8f
            }
            assertTrue("height grid=$g ${n}x$m fs=$fs c=${p.circleDp} need=$need real=$h", need <= h || p.circleDp == 28f)
        }
    }

    @Test fun reportedSizesNeverPushTheListPastWhatAndroidAccepts() {
        val fixed = WidgetSizing.QUICK_ADD_SIZES
        assertEquals(WidgetSizing.MAX_RESPONSIVE_SIZES, fixed.size)
        val merged = WidgetSizing.withExactSizes(fixed, listOf(211.4f to 124.2f, 173f to 262f, 211f to 124f, 5f to 5f))
        assertTrue(merged.size <= WidgetSizing.MAX_RESPONSIVE_SIZES)
        assertTrue(211f to 124f in merged)
        assertTrue(173f to 262f in merged)
        assertEquals(merged.size, merged.distinct().size)
        // nothing reported: the fixed list is untouched
        assertEquals(fixed, WidgetSizing.withExactSizes(fixed, emptyList()))
    }

    @Test fun theFixedListAloneStillCoversThePhonesItWasMeasuredOn() {
        // safety net for launchers that report no sizes: Samsung and Pixel keep working
        assertEquals(QuickAddMode.PAIR, planFor(211f, 124f).mode)
        assertEquals(QuickAddMode.GRID, planFor(211f, 261f).mode)
        assertEquals(QuickAddMode.PAIR, planFor(146f, 70f).mode)
        assertEquals(QuickAddMode.GRID, planFor(146f, 150f).mode)
    }

    @Test fun pairCirclesAlwaysFitTheRealWidgetWhicheverSizeIsPicked() {
        for (w in 110..260 step 2) for (h in 40..140 step 2) {
            val p = planFor(w.toFloat(), h.toFloat())
            if (p.mode != QuickAddMode.PAIR) continue
            assertTrue("height real=${w}x$h", p.circleDp <= h - 12f || p.circleDp == 28f)
            assertTrue("width real=${w}x$h", 2 * p.circleDp <= w - 16f || p.circleDp == 28f)
        }
    }

    @Test fun aNarrowTallWidgetGetsTheGrid() {
        assertEquals(QuickAddMode.GRID, modeFor(240f, 170f, 1f))
    }

    @Test fun budgetsAlwaysFitTheRealHeightWhicheverSizeIsPicked() {
        for (realW in 110..500 step 20) for (realH in 60..700 step 3) for (n in 1..12) {
            val (w, h) = WidgetSizing.pickSize(WidgetSizing.BUDGETS_SIZES, realW.toFloat(), realH.toFloat())
            val used = when (WidgetSizing.budgetsKind(w, h)) {
                WidgetSizing.BudgetsKind.LIST -> WidgetSizing.budgetsUsedHeight(WidgetSizing.budgetsPlan(w, h, n))
                WidgetSizing.BudgetsKind.STRIP, WidgetSizing.BudgetsKind.TINY -> {
                    val g = WidgetSizing.budgetsGlance(w, h)
                    WidgetSizing.budgetContentHeight(g.scale) + 2f * g.padDp
                }
                WidgetSizing.BudgetsKind.HERO -> 123f * WidgetSizing.budgetsHeroScale(w, h).coerceAtMost(1.04f)
            }
            // A widget below every size's minimum falls back to the smallest one; only check real sizes the
            // launcher can produce (the minimum resize size is 110 x 60).
            if (realW >= 110 && realH >= 60) assertTrue("real=${realW}x$realH n=$n used=$used", used <= realH)
        }
    }

    @Test fun budgetsShowThreeRowsFromAbout190dpAndMoreAsItGrows() {
        fun rows(realH: Float): Int {
            val (w, h) = WidgetSizing.pickSize(WidgetSizing.BUDGETS_SIZES, 322f, realH)
            return WidgetSizing.budgetsPlan(w, h, 12).rows
        }
        assertEquals(2, rows(160f))
        assertEquals(3, rows(200f))
        assertEquals(5, rows(300f))
        assertEquals(9, rows(480f))
    }

    // ---- Total balance and Budgets at small sizes -------------------------------

    private fun overviewKindFor(w: Float, h: Float): WidgetSizing.OverviewKind {
        val (pw, ph) = WidgetSizing.pickSize(WidgetSizing.OVERVIEW_SIZES, w, h)
        return WidgetSizing.overviewKind(pw, ph)
    }

    private fun budgetsKindFor(w: Float, h: Float): WidgetSizing.BudgetsKind {
        val (pw, ph) = WidgetSizing.pickSize(WidgetSizing.BUDGETS_SIZES, w, h)
        return WidgetSizing.budgetsKind(pw, ph)
    }

    @Test fun overviewPicksTheRightLayoutForEachSmallSize() {
        val k = WidgetSizing.OverviewKind.values().associateBy { it.name }
        assertEquals(k["STRIP"], WidgetSizing.overviewKind(322f, 80f))    // 4 x 1
        assertEquals(k["STRIP"], WidgetSizing.overviewKind(322f, 107f))   // a 4 x 1 on Samsung
        assertEquals(k["MINI"], WidgetSizing.overviewKind(322f, 125f))    // a short 4 x 2
        assertEquals(k["FULL"], WidgetSizing.overviewKind(322f, 200f))
        assertEquals(k["TINY"], WidgetSizing.overviewKind(146f, 70f))     // 2 x 1
        assertEquals(k["TINY"], WidgetSizing.overviewKind(146f, 120f))
        assertEquals(k["FULL"], WidgetSizing.overviewKind(146f, 146f))    // 2 x 2: the amount gets a full-width line
        assertEquals(k["FULL"], WidgetSizing.overviewKind(146f, 300f))
    }

    @Test fun overviewRealSizesReachTheRightLayoutThroughTheLauncherPick() {
        assertEquals(WidgetSizing.OverviewKind.TINY, overviewKindFor(146f, 75f))
        assertEquals(WidgetSizing.OverviewKind.STRIP, overviewKindFor(322f, 75f))
        assertEquals(WidgetSizing.OverviewKind.STRIP, overviewKindFor(322f, 107f))
        assertEquals(WidgetSizing.OverviewKind.MINI, overviewKindFor(322f, 130f))
        assertEquals(WidgetSizing.OverviewKind.FULL, overviewKindFor(150f, 150f))
        assertEquals(WidgetSizing.OverviewKind.FULL, overviewKindFor(322f, 300f))
    }

    @Test fun overviewGlanceAlwaysFitsItsHeight() {
        for (w in 110..400 step 10) for (h in 60..111) {
            val kind = if (w < 180) WidgetSizing.OverviewKind.TINY else WidgetSizing.OverviewKind.STRIP
            val p = WidgetSizing.overviewGlance(kind, w.toFloat(), h.toFloat())
            val labelH = if (p.showLabel) kotlin.math.ceil(p.labelSp * 1.17f) + 2f else 0f
            assertTrue("w=$w h=$h", 16f + labelH + p.boxDp <= h)
            assertTrue(p.boxDp >= 24f)
        }
    }

    @Test fun overviewGlanceDropsTheLabelOnlyWhenHeightIsTight() {
        assertFalse(WidgetSizing.overviewGlance(WidgetSizing.OverviewKind.STRIP, 322f, 60f).showLabel)
        assertTrue(WidgetSizing.overviewGlance(WidgetSizing.OverviewKind.STRIP, 322f, 80f).showLabel)
        assertTrue(WidgetSizing.overviewGlance(WidgetSizing.OverviewKind.TINY, 146f, 80f).showLabel)
    }

    @Test fun budgetsPickTheRightLayoutForEachSmallSize() {
        val k = WidgetSizing.BudgetsKind.values().associateBy { it.name }
        assertEquals(k["STRIP"], WidgetSizing.budgetsKind(322f, 80f))     // 4 x 1
        assertEquals(k["STRIP"], WidgetSizing.budgetsKind(322f, 107f))
        assertEquals(k["LIST"], WidgetSizing.budgetsKind(322f, 125f))
        assertEquals(k["TINY"], WidgetSizing.budgetsKind(146f, 75f))      // 2 x 1
        assertEquals(k["TINY"], WidgetSizing.budgetsKind(146f, 115f))
        assertEquals(k["HERO"], WidgetSizing.budgetsKind(146f, 146f))     // 2 x 2
        assertEquals(k["LIST"], WidgetSizing.budgetsKind(146f, 200f))
    }

    @Test fun budgetsRealSizesReachTheRightLayoutThroughTheLauncherPick() {
        assertEquals(WidgetSizing.BudgetsKind.TINY, budgetsKindFor(146f, 75f))
        assertEquals(WidgetSizing.BudgetsKind.STRIP, budgetsKindFor(322f, 75f))
        assertEquals(WidgetSizing.BudgetsKind.STRIP, budgetsKindFor(322f, 107f))
        assertEquals(WidgetSizing.BudgetsKind.LIST, budgetsKindFor(322f, 125f))   // a 4 x 1.5 keeps the header
        assertEquals(WidgetSizing.BudgetsKind.HERO, budgetsKindFor(150f, 150f))
        assertEquals(WidgetSizing.BudgetsKind.HERO, budgetsKindFor(150f, 175f))
        assertEquals(WidgetSizing.BudgetsKind.LIST, budgetsKindFor(150f, 260f))
    }

    @Test fun budgetsShowTheAmountLeftOnlyWhereItFits() {
        assertFalse(WidgetSizing.budgetsShowLeft(146f))
        assertTrue(WidgetSizing.budgetsShowLeft(322f))
    }

    @Test fun everyListedSizeIsAnArrangementItWasMeantFor() {
        // The size lists must not silently land an entry in the wrong arrangement.
        for ((w, h) in WidgetSizing.OVERVIEW_SIZES) {
            val kind = WidgetSizing.overviewKind(w, h)
            if (h < 112f) assertTrue("$w x $h", kind == WidgetSizing.OverviewKind.TINY || kind == WidgetSizing.OverviewKind.STRIP)
        }
        val b = WidgetSizing.BUDGETS_SIZES.map { WidgetSizing.budgetsKind(it.first, it.second) }.toSet()
        assertEquals(setOf(WidgetSizing.BudgetsKind.TINY, WidgetSizing.BudgetsKind.STRIP, WidgetSizing.BudgetsKind.HERO, WidgetSizing.BudgetsKind.LIST), b)
        val o = WidgetSizing.OVERVIEW_SIZES.map { WidgetSizing.overviewKind(it.first, it.second) }.toSet()
        assertEquals(WidgetSizing.OverviewKind.values().toSet(), o)
    }

    private val crowded = listOf(
        WidgetSizing.BudgetText("Monthly Spending", "Near limit", "RM20.40 left", "95%"),
    )

    @Test
    fun budgetsStackRatherThanCutTheName() {
        val list = WidgetSizing.budgetsList(330f, 200f, 1f, crowded)
        assertTrue(list.plan.stacked)
        assertTrue(list.showLeft)
    }

    @Test
    fun budgetsStayOnOneLineWhenEverythingFits() {
        val row = listOf(WidgetSizing.BudgetText("Food", "", "RM5 left", "9%"))
        assertFalse(WidgetSizing.budgetsList(330f, 200f, 1f, row).plan.stacked)
    }

    @Test
    fun shortBudgetsDropTheAmountLeftInsteadOfStacking() {
        val list = WidgetSizing.budgetsList(330f, 100f, 1f, crowded)
        assertFalse(list.plan.stacked)
        assertFalse(list.showLeft)
    }

    @Test
    fun stackedRowsStayInsideTheWidget() {
        for (h in 115..500) {
            val plan = WidgetSizing.budgetsPlan(300f, h.toFloat(), 8, stacked = true)
            assertTrue("$h", WidgetSizing.budgetsUsedHeight(plan) <= h)
        }
    }

    @Test
    fun pillsSitSideBySideOnlyWhenBothFit() {
        val amounts = listOf("RM800.00", "RM479.60")
        val captions = listOf("Income · Dec", "Spent · Dec")
        assertFalse(WidgetSizing.overviewPillsFit(190f, false, 0.9f, 1f, amounts, captions))
        assertTrue(WidgetSizing.overviewPillsFit(320f, false, 1f, 1f, amounts, captions))
        assertFalse(WidgetSizing.overviewPillsFit(320f, false, 1f, 1.8f, amounts, captions))
    }

    private val overviewText = WidgetSizing.OverviewText(
        "RM1,200.00", "RM519.79", "Income · Dec", "Spent · Dec", "Net · Dec", "+RM680.21",
        "Next bill · Google Ai Pro · in 6 days · RM97.99", "Next bill · Google Ai Pro",
        "in 6 days · RM97.99", "Bill in 6 days · RM97.99",
    )

    @Test
    fun netAndBillBothShowWhenThereIsRoom() {
        val p = WidgetSizing.overviewPlan(185f, 229f, 1f, overviewText)!!
        assertTrue(p.net != WidgetSizing.NetRow.HIDDEN)
        assertEquals(WidgetSizing.Note.TWO_LINES, p.note)
    }

    @Test
    fun overviewNeverOverflowsAndGrowingNeverDropsTheNet() {
        for (fs in listOf(0.85f, 1f, 1.3f, 2f)) {
            for (w in 110..440 step 5) {
                var hadNet = false
                var hadCaptions = false
                var hadNote = WidgetSizing.Note.NONE
                for (h in 112..400) {
                    val p = WidgetSizing.overviewPlan(w.toFloat(), h.toFloat(), fs, overviewText)
                    if (p == null) continue
                    assertTrue("$w x $h @$fs", WidgetSizing.overviewHeight(p, fs) <= h)
                    val net = p.net != WidgetSizing.NetRow.HIDDEN
                    // Captions and the bill outrank the net, so it may go only when one of them appears.
                    if (!p.mini && hadNet && p.captions == hadCaptions && p.note == hadNote) assertTrue("$w x $h @$fs lost net", net)
                    hadNet = !p.mini && net
                    hadCaptions = p.captions
                    hadNote = p.note
                }
            }
        }
    }

    @Test
    fun aTallWidgetNeverGetsTheCompactLayoutStretchedFromTheFixedList() {
        for (w in 300..420 step 10) {
            for (h in 192..400) {
                val (pw, ph) = WidgetSizing.pickSize(WidgetSizing.OVERVIEW_SIZES, w.toFloat(), h.toFloat())
                val p = WidgetSizing.overviewPlan(pw, ph, 1f, overviewText)!!
                assertFalse("$w x $h planned as $pw x $ph", p.mini)
                assertTrue("$w x $h lost net", p.net != WidgetSizing.NetRow.HIDDEN)
            }
        }
    }

    @Test
    fun aLoneLongAmountIsNotCutOnANarrowWidget() {
        for (w in 140..179) {
            val pad = WidgetSizing.overviewPillPad(w.toFloat(), true, 0.9f, 1f, "RM1,998,800.10")
            val room = WidgetSizing.overviewPillTextWidth(w.toFloat(), false, true, 0.9f) + 2f * (12f * 0.9f - pad)
            assertTrue("$w", WidgetSizing.textWidth("RM1,998,800.10", 10f) <= room)
        }
    }

    @Test
    fun narrowTwoByTwoOverviewProducesValidCompactPlan() {
        for ((w, h) in listOf(140f to 140f, 146f to 150f)) {
            val p = WidgetSizing.overviewPlan(w, h, 1f, overviewText)
            assertTrue("expected non-null plan for $w x $h", p != null)
            assertTrue("expected $w x $h not to overflow", WidgetSizing.overviewHeight(p!!, 1f) <= h)
        }
    }

    @Test
    fun netMovesUnderItsLabelOrHidesWhenItDoesNotFit() {
        fun row(width: Float, spare: Float) =
            WidgetSizing.overviewNetRow(width, spare, 1f, 1f, "Net · Dec", "-€1,998,800.10")
        assertEquals(WidgetSizing.NetRow.INLINE, row(300f, 0f))
        assertEquals(WidgetSizing.NetRow.STACKED, row(150f, 30f))
        assertEquals(WidgetSizing.NetRow.HIDDEN, row(150f, 5f))
    }

    @Test
    fun tamilAndMalayLongLabelsFitWithoutOverflow() {
        assertTrue(WidgetSizing.textWidth("வார்ப்புருக்கள்", 12f) > WidgetSizing.textWidth("Templates", 12f))
        val en = WidgetSizing.quickAdd(310f, 115f, 1.0f, "Templates")
        val ta = WidgetSizing.quickAdd(310f, 115f, 1.0f, "வார்ப்புருக்கள்")
        val ms = WidgetSizing.quickAdd(310f, 115f, 1.5f, "Perbelanjaan")
        if (ta.labels) assertTrue(ta.labelSp <= en.labelSp)
        if (ms.labels) assertTrue(ms.labelSp in 10f..15f)
        val budgetsTa = WidgetSizing.budgetsList(
            300f,
            236f,
            1.5f,
            listOf(WidgetSizing.BudgetText("உணவகம்", "வரம்பை நெருங்குகிறது", "RM64.00 மீதி", "84%")),
        )
        assertTrue(WidgetSizing.budgetsUsedHeight(budgetsTa.plan) <= 236f)
    }
}
