package com.coinpath.app.widget

import kotlin.math.ceil
import kotlin.math.max
import kotlin.math.min
import kotlin.math.roundToInt

/**
 * Pure size maths for the home-screen widgets. No Android classes on purpose,
 * so it can be unit-tested on the JVM (see WidgetSizingTest).
 *
 * RemoteViews cannot measure anything, so each widget is described by a DESIGN
 * size: the width/height its XML needs at scale 1.0. The widget's real size
 * divided by the design size gives one uniform scale factor, which the
 * providers apply to text, padding and (Android 12+) element sizes. At the
 * design size the scale is exactly 1.0, so today's look is unchanged there.
 */
internal object WidgetSizing {

    /** Roboto ascent + descent with font padding, as a multiple of the font size. */
    private const val LINE_FACTOR = 1.17f

    fun clamp(v: Float, lo: Float, hi: Float): Float = max(lo, min(hi, v))

    /**
     * Uniform scale for a widget of [widthDp] x [heightDp] whose content needs
     * [designW] x [designH] at scale 1. The tighter axis wins, so nothing
     * overflows. Rounded to 0.05 steps so a drag-resize does not repaint with
     * tiny differences. Non-positive inputs give 1.0 (launcher reported nothing).
     */
    fun scale(
        widthDp: Float,
        heightDp: Float,
        designW: Float,
        designH: Float,
        lo: Float,
        hi: Float,
    ): Float {
        if (widthDp <= 0f || heightDp <= 0f || designW <= 0f || designH <= 0f) return 1f
        val raw = min(widthDp / designW, heightDp / designH)
        return (clamp(raw, lo, hi) * 20f).roundToInt() / 20f
    }

    // ---- Overview ------------------------------------------------------------

    /** Height (dp) the Overview XML needs at scale 1 for what is currently shown. */
    fun overviewDesignHeight(mini: Boolean, short: Boolean, noteShown: Boolean, netShown: Boolean): Float {
        if (mini) return OV_MINI_H
        // padding 20 + header 34 + balance 48 + pills 64 (46 without captions),
        // then the optional note line (+27) and net row (+20).
        return (if (short) 148f else 166f) + (if (noteShown) 27f else 0f) + (if (netShown) 20f else 0f)
    }

    fun overviewDesignWidth(mini: Boolean, narrow: Boolean): Float = when {
        narrow -> 150f
        mini -> 230f
        else -> 250f
    }

    fun overviewScale(
        widthDp: Float,
        heightDp: Float,
        mini: Boolean,
        narrow: Boolean,
        short: Boolean,
        noteShown: Boolean,
        netShown: Boolean,
    ): Float = scale(
        widthDp,
        heightDp,
        overviewDesignWidth(mini, narrow),
        overviewDesignHeight(mini, short, noteShown, netShown),
        lo = 0.9f,
        hi = 1.3f,
    )

    private const val OV_MINI_H = 112f

    // ---- Budgets -------------------------------------------------------------

    private const val BD_CHROME_H = 52f   // padding 26 + header ~26
    private const val BD_ROW_H = 46f

    /** How many of the (up to 3) budget rows fit at scale 1. */
    fun budgetRowsThatFit(heightDp: Float): Int =
        ((heightDp - BD_CHROME_H) / BD_ROW_H).toInt().coerceIn(1, 3)

    fun budgetsScale(widthDp: Float, heightDp: Float, rowsShown: Int): Float = scale(
        widthDp,
        heightDp,
        designW = 250f,
        designH = BD_CHROME_H + max(1, rowsShown) * BD_ROW_H,
        lo = 0.9f,
        hi = 1.25f,
    )

    // ---- Quick Add -----------------------------------------------------------

    data class QuickAddPlan(
        /** Labels under the buttons (the "labelled" layout) or icons only. */
        val labels: Boolean,
        val circleDp: Float,
        val iconDp: Float,
        val labelSp: Float,
    )

    private const val QA_MAX_CIRCLE = 64f
    private const val QA_MIN_CIRCLE = 28f
    private const val QA_TOUCH_MIN = 48f     // smallest circle that keeps its labels
    private const val QA_LABEL_MIN_CELL = 56f
    private const val QA_LABEL_GAP = 6f
    private const val QA_CELL_MARGIN = 4f

    /**
     * Four equal cells. Labelled layout: padding 6 / 8, label under each circle.
     * Compact layout: padding 8 / 6, circle only. The circle is as large as
     * both axes allow (never wider than its cell, never taller than the space
     * left after the label), capped so a huge widget does not get huge buttons.
     * Labels are kept only while the circle stays a comfortable touch target.
     */
    fun quickAdd(widthDp: Float, heightDp: Float, fontScale: Float): QuickAddPlan {
        val w = if (widthDp > 0f) widthDp else 250f
        val h = if (heightDp > 0f) heightDp else 110f
        val fs = if (fontScale > 0f) fontScale else 1f

        val cellL = (w - 12f) / 4f
        var sp = 13f
        var d = QA_MIN_CIRCLE
        repeat(2) {
            val label = ceil(sp * fs * LINE_FACTOR) + QA_LABEL_GAP
            d = clamp(min(cellL - QA_CELL_MARGIN, (h - 16f) - label), QA_MIN_CIRCLE, QA_MAX_CIRCLE)
            sp = clamp(d * 0.23f, 11f, 14f)
        }
        if (cellL >= QA_LABEL_MIN_CELL && d >= QA_TOUCH_MIN) {
            return QuickAddPlan(true, d, d / 2f, sp)
        }

        val cellC = (w - 16f) / 4f
        val dc = clamp(min(cellC - QA_CELL_MARGIN, h - 12f), QA_MIN_CIRCLE, QA_MAX_CIRCLE)
        return QuickAddPlan(false, dc, dc / 2f, 0f)
    }
}
