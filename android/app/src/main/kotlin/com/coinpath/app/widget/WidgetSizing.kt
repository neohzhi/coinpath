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
 *
 * The numbers below mirror the XML layouts (they are the "design size"). When a
 * layout's dp values change, change them here too; the unit tests pin the
 * behaviour so a drift shows up as a failing test, not as a clipped widget.
 */
internal object WidgetSizing {

    /** Roboto ascent + descent with font padding, as a multiple of the font size. */
    private const val LINE_FACTOR = 1.17f

    fun clamp(v: Float, lo: Float, hi: Float): Float = max(lo, min(hi, v))

    // ---- Sizes the widgets are laid out for (Android 12+) ---------------------
    //
    // The launcher is given one finished layout per size below. Android's rule
    // (RemoteViews.findBestFitLayout): among the layouts that FIT the widget (both
    // sides no bigger than it, +1dp), take the one NEAREST to its real size
    // (smallest squared distance); if none fits, the smallest. Each layout is planned
    // for its own size, so it always fits, and nothing depends on the launcher
    // reporting the right size to us at the right moment. At most 16 sizes.
    // The points follow where the plans change (see the unit tests) and start at
    // each widget's minimum resize size.

    private fun lattice(widths: FloatArray, heights: FloatArray): List<Pair<Float, Float>> =
        widths.flatMap { w -> heights.map { h -> w to h } }

    /**
     * Quick Add. The arrangement follows the widget's SHAPE, not a fixed width, because the
     * size of "2 cells" differs a lot between phones (about 145dp wide x 70 tall on a Pixel,
     * about 210 x 125 on a Samsung): a squarish or narrow widget (a 2 x 1) keeps only Expense
     * and Income; a wide, short one (3 x 1, 4 x 1) is a row of four; a tall enough one (2 x 2
     * and up) is a 2 x 2 grid. Android allows at most 16 sizes, so each arrangement gets only
     * the sizes where its plan really changes, and the picked size's own shape decides.
     */
    val QUICK_ADD_SIZES: List<Pair<Float, Float>> = listOf(
        // 2 x 1 pair: the narrowest, a Pixel's / Samsung's, and one tall enough to centre (170x120).
        110f to 40f, 140f to 70f, 170f to 100f, 170f to 120f,
        // Rows (wide and short); 310x115 is already tall enough to centre.
        200f to 70f, 260f to 95f, 310f to 115f,
        // 2 x 2 grids, narrow: a Pixel's 2 x 2 (120x140), a 3 x 2 on a Pixel (200x140), and a tall one (a grid is
        // tall enough to centre from about 215dp) ...
        120f to 140f, 200f to 140f, 200f to 220f,
        // ... and wide (from a 4 x 2 up). The mid heights keep large-font phones on the grid; 240x220 and
        // 310x220 are tall enough to centre, and every taller widget uses them.
        240f to 140f, 240f to 170f, 240f to 220f,
        310f to 140f, 310f to 170f, 310f to 220f,
        // (16 in all: the most Android accepts.)
    )

    /**
     * Budgets: small arrangements first (2 x 1, 4 x 1, 2 x 2), then the list, whose wide
     * heights step by one comfortable row (46dp).
     */
    val BUDGETS_SIZES: List<Pair<Float, Float>> = listOf(
        140f to 60f,                                   // 2 x 1: one budget, no amount left
        230f to 60f, 310f to 60f, 310f to 90f,         // 4 x 1: one budget, one row
        110f to 130f, 140f to 165f,                    // 2 x 2: one budget as a card
        140f to 190f, 140f to 300f,                    // narrow list (amount left hidden)
        300f to 110f, 300f to 144f, 300f to 190f, 300f to 236f,
        300f to 282f, 300f to 328f, 300f to 374f, 300f to 420f,
    )

    /**
     * Overview: 2 x 1 and 4 x 1 glance layouts, then the compact 4 x 2 and the full layout.
     * Below 180 wide it is the narrow variant.
     */
    val OVERVIEW_SIZES: List<Pair<Float, Float>> = listOf(
        110f to 60f, 140f to 60f,                      // 2 x 1: label + amount
        200f to 60f, 310f to 60f, 310f to 90f,         // 4 x 1: amount + "+ Expense"
        180f to 115f, 300f to 115f,                    // 4 x 2, compact
        140f to 140f, 140f to 175f, 140f to 240f,      // 2 x 2 and taller, narrow
        // 192: the first height with room for the full layout plus net and bill. Without it, a
        // 200dp widget got the 150dp compact layout stretched.
        180f to 150f, 180f to 192f, 300f to 150f, 300f to 192f, 300f to 205f,
    )

    /** What the Android launcher does with [sizes] for a widget of [widthDp] x [heightDp]. */
    fun pickSize(sizes: List<Pair<Float, Float>>, widthDp: Float, heightDp: Float): Pair<Float, Float> {
        val fitting = sizes.filter { (w, h) ->
            kotlin.math.ceil(widthDp) + 1 > w && kotlin.math.ceil(heightDp) + 1 > h
        }
        if (fitting.isEmpty()) return sizes.minByOrNull { it.first * it.second }!!
        return fitting.minByOrNull { (w, h) ->
            val dx = widthDp - w
            val dy = heightDp - h
            dx * dx + dy * dy
        }!!
    }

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

    // ---- Text fitting --------------------------------------------------------

    /** Advance of one glyph in em, deliberately a touch wide (bold, tabular digits). */
    private fun glyphEm(c: Char): Float = when {
        c == ' ' -> 0.26f
        c == '.' || c == ',' || c == ':' || c == '\'' -> 0.30f
        c == '-' || c == '+' -> 0.40f
        c.isDigit() -> 0.60f
        c.isUpperCase() -> 0.72f
        c.code in 0x0B80..0x0BFF -> 0.85f  // Tamil
        c.code >= 0x2E80 -> 1.0f            // CJK
        else -> 0.62f
    }

    /**
     * Largest size in [minSp, maxSp] at which [text] (bold, one line) fits in
     * [widthDp]. Money must never be cut ("RM12,34..." reads as another amount),
     * so amounts shrink to fit instead of being ellipsized. A [minSp] floor keeps
     * it legible; below that the TextView ellipsizes as before.
     */
    fun fitSp(text: String, maxSp: Float, widthDp: Float, minSp: Float = 11f): Float {
        if (text.isEmpty() || widthDp <= 0f) return maxSp
        return clamp(widthDp / textWidth(text, 1f), min(minSp, maxSp), maxSp)
    }

    /** Estimated width of [text] on one line. Pass sp x font scale to get dp. */
    fun textWidth(text: String, sp: Float): Float {
        var em = 0f
        for (ch in text) em += glyphEm(ch)
        return em * 1.08f * sp
    }

    // ---- Overview ------------------------------------------------------------

    private const val OV_MINI_H = 112f

    enum class OverviewKind { TINY, STRIP, MINI, FULL }

    /** Content height below which the Overview is a single-line glance (2 x 1 / 4 x 1). */
    private const val OV_GLANCE_BELOW = 112f
    private const val OV_NARROW_FULL_FROM = 140f

    /**
     * Which Overview layout suits this size ([contentHeightDp] is already divided by the
     * font scale):
     *  - TINY  (2 x 1, narrow and short): label and amount, the whole widget opens the app;
     *  - STRIP (4 x 1, wide and short): label and amount, plus the "+ Expense" button;
     *  - MINI  (wide, about 4 x 2): the compact layout with both month pills;
     *  - FULL  (everything else, including a 2 x 2: the amount gets its own full-width line
     *    instead of sharing a row with the button, so long amounts are not squeezed).
     */
    fun overviewKind(widthDp: Float, contentHeightDp: Float): OverviewKind {
        val narrow = widthDp < 180f
        return when {
            contentHeightDp < OV_GLANCE_BELOW -> if (narrow) OverviewKind.TINY else OverviewKind.STRIP
            narrow -> if (contentHeightDp < OV_NARROW_FULL_FROM) OverviewKind.TINY else OverviewKind.FULL
            contentHeightDp < 150f -> OverviewKind.MINI
            else -> OverviewKind.FULL
        }
    }

    data class GlancePlan(
        /** The small label above the amount; dropped when the height only fits the amount. */
        val showLabel: Boolean,
        /** Height of the amount's box (dp); the amount auto-sizes to it. */
        val boxDp: Float,
        val labelSp: Float,
    )

    /**
     * Plan for the TINY / STRIP layouts. Padding is 8dp top and bottom; the amount's box takes
     * what is left after the label (and 2dp of slack), so it fits even at the smallest height.
     */
    fun overviewGlance(kind: OverviewKind, widthDp: Float, heightDp: Float): GlancePlan {
        val strip = kind == OverviewKind.STRIP
        val s = scale(widthDp, heightDp, if (strip) 230f else 130f, 60f, 0.9f, 1.3f)
        val labelSp = (if (strip) 12f else 11f) * s
        val showLabel = heightDp >= 66f
        val labelH = if (showLabel) ceil(labelSp * LINE_FACTOR) + 2f else 0f
        val box = clamp(heightDp - 18f - labelH, 24f, if (strip) 52f else 44f)
        return GlancePlan(showLabel, box, labelSp)
    }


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
        netStacked: Boolean = false,
    ): Float = scale(
        widthDp,
        heightDp,
        overviewDesignWidth(mini, narrow),
        overviewDesignHeight(mini, short, noteShown, netShown) + (if (netStacked) OV_NET_LABEL_H else 0f),
        lo = 0.9f,
        hi = 1.5f,
    )

    /** Smallest amount size at which two pills still sit side by side. */
    private const val OV_PAIR_MIN_SP = 12f

    /**
     * Whether income and spending fit side by side with nothing cut off. [captions] is empty
     * when the layout shows none.
     */
    fun overviewPillsFit(
        widthDp: Float,
        mini: Boolean,
        scale: Float,
        fontScale: Float,
        amounts: List<String>,
        captions: List<String>,
    ): Boolean {
        val room = overviewPillTextWidth(widthDp, mini, false, scale)
        val glyph = 12f * max(1f, scale) + 4f    // arrow and its gap, on the caption line
        return amounts.all { textWidth(it, OV_PAIR_MIN_SP * fontScale) <= room } &&
            captions.all { textWidth(it, 11f * scale * fontScale) + glyph <= room }
    }

    enum class NetRow { INLINE, STACKED, HIDDEN }

    /** Extra height (dp) the net label needs on its own line. */
    const val OV_NET_LABEL_H = 18f

    /**
     * The month's net beside its label when both fit, otherwise under it when [spareDp]
     * holds another line, otherwise not at all.
     */
    fun overviewNetRow(
        widthDp: Float,
        spareDp: Float,
        scale: Float,
        fontScale: Float,
        label: String,
        amount: String,
    ): NetRow {
        val room = widthDp - 28f
        val inline = textWidth(label, 12f * scale * fontScale) + 8f +
            textWidth(amount, 15f * scale * fontScale)
        return when {
            inline <= room -> NetRow.INLINE
            spareDp >= OV_NET_LABEL_H -> NetRow.STACKED
            else -> NetRow.HIDDEN
        }
    }

    /**
     * Width (dp) available to the text inside one income / spending pill. Mirrors
     * cp_widget_overview(.mini): root padding, the gap between the two pills,
     * the pill's own padding and (mini) its glyph. With [single] only one
     * pill is shown and it takes the full row.
     */
    /**
     * Side padding of a full-layout pill: tightened when a lone amount would otherwise be cut
     * (a narrow widget with a very long amount).
     */
    fun overviewPillPad(widthDp: Float, single: Boolean, scale: Float, fontScale: Float, amount: String): Float {
        val room = overviewPillTextWidth(widthDp, false, single, scale)
        return if (single && textWidth(amount, 10f * fontScale) > room) 6f else 12f * scale
    }

    fun overviewPillTextWidth(widthDp: Float, mini: Boolean, single: Boolean, scale: Float): Float {
        val pills = if (single) 1f else 2f
        return if (mini) {
            val row = widthDp - 26f - (if (single) 4f else 8f)
            row / pills - 18f - 20f
        } else {
            val row = widthDp - 16f - 12f - 6f - (if (single) 4f else 8f)
            row / pills - 24f * scale
        }
    }

    // ---- Overview: what fits --------------------------------------------------

    enum class Note { NONE, ONE_LINE, TWO_LINES, SHORT }

    /** Texts the Overview may show; an empty note or net means there is none. */
    data class OverviewText(
        val income: String,
        val expense: String,
        val incomeLabel: String,
        val expenseLabel: String,
        val netLabel: String = "",
        val net: String = "",
        val note: String = "",
        /** The note split over two lines; [noteDetail] (date and amount) is never cut. */
        val noteTitle: String = "",
        val noteDetail: String = "",
        val noteShort: String = "",
    )

    data class OverviewPlan(
        val mini: Boolean,
        val scale: Float,
        val captions: Boolean,
        val single: Boolean,
        val note: Note,
        val net: NetRow,
    )

    private const val OV_SLACK = 2f

    private fun line(baseSp: Float, scale: Float, fontScale: Float) =
        ceil(max(10f, baseSp * scale) * fontScale * LINE_FACTOR)

    /** Height (dp) of the layout drawn as [p]. Mirrors cp_widget_overview(.mini). */
    fun overviewHeight(p: OverviewPlan, fontScale: Float, resizable: Boolean = true): Float {
        val s = p.scale
        val grow = max(1f, s)
        val box = if (resizable) s else 1f
        val button = 34f * if (resizable) grow else 1f
        val noteLines = when (p.note) {
            Note.NONE -> 0
            Note.TWO_LINES -> 2
            else -> 1
        }
        var h = if (p.mini) {
            16f + line(12f, s, fontScale) + 2f + max(38f * box, button) +
                14f + max(14f * grow, line(15f, s, fontScale))
        } else {
            val caption = if (p.captions) line(11f, s, fontScale) else 0f
            20f + max(button, line(12f, s, fontScale)) + 2f + 46f * box +
                25f * s + max(12f * grow, caption) + 4f + line(17f, s, fontScale)
        }
        if (noteLines > 0) h += (if (p.mini) 3f else 8f) + noteLines * line(11f, s, fontScale)
        if (p.net != NetRow.HIDDEN) h += line(15f, s, fontScale)
        if (p.net == NetRow.STACKED) h += line(12f, s, fontScale)
        return h
    }

    /**
     * What the MINI or FULL layout shows at this size, or null when neither fits. Every
     * optional part is kept if it fits at any allowed scale; text shrinks (down to 0.9)
     * before a part is dropped. The bill note outranks the net.
     */
    fun overviewPlan(
        widthDp: Float,
        heightDp: Float,
        fontScale: Float,
        text: OverviewText,
        resizable: Boolean = true,
    ): OverviewPlan? {
        val kind = overviewKind(widthDp, heightDp / max(1f, fontScale))
        if (kind == OverviewKind.TINY || kind == OverviewKind.STRIP) return null
        val narrow = widthDp < 180f
        val layouts = when {
            kind == OverviewKind.MINI -> listOf(true)
            narrow -> listOf(false, true) // 2x2 narrow (140-155dp) falls back to compact mini instead of TINY
            else -> listOf(false, true) // a barely-tall widget falls back to the compact layout
        }
        for (mini in layouts) {
            val top = overviewScale(widthDp, heightDp / max(1f, fontScale), mini, narrow, false, false, false)
            val scales = generateSequence(top) { it - 0.05f }.takeWhile { it > 0.899f }.toList()

            fun attempt(captions: Boolean, note: Note, net: Boolean): OverviewPlan? {
                for (s in scales) {
                    val row = if (net) netPlacement(widthDp, mini, s, fontScale, text) else NetRow.HIDDEN
                    if (net && row == NetRow.HIDDEN) continue
                    if (note != Note.NONE && !noteFits(widthDp, mini, s, fontScale, note, text)) continue
                    val single = narrow || !overviewPillsFit(
                        widthDp, mini, s, fontScale,
                        listOf(text.income, text.expense),
                        if (captions) listOf(text.incomeLabel, text.expenseLabel) else emptyList(),
                    )
                    val p = OverviewPlan(mini, s, captions, single, note, row)
                    if (overviewHeight(p, fontScale, resizable) <= heightDp - OV_SLACK) return p
                }
                return null
            }

            val captions = !mini && attempt(true, Note.NONE, false) != null
            val notes = if (text.note.isEmpty()) emptyList()
            else listOf(Note.ONE_LINE, Note.TWO_LINES, Note.SHORT)
            val hasNet = text.net.isNotEmpty()
            val choices = buildList {
                if (hasNet) notes.forEach { add(it to true) }
                notes.forEach { add(it to false) }
                if (hasNet) add(Note.NONE to true)
                add(Note.NONE to false)
            }
            for ((note, net) in choices) attempt(captions, note, net)?.let { return it }
        }
        return null
    }

    private fun netPlacement(
        widthDp: Float,
        mini: Boolean,
        scale: Float,
        fontScale: Float,
        text: OverviewText,
    ): NetRow {
        val row = overviewNetRow(widthDp, OV_NET_LABEL_H, scale, fontScale, text.netLabel, text.net)
        if (row != NetRow.STACKED) return row
        val room = widthDp - 28f
        val fits = !mini && textWidth(text.net, 11f * fontScale) <= room &&
            textWidth(text.netLabel, 12f * scale * fontScale) <= room
        return if (fits) NetRow.STACKED else NetRow.HIDDEN
    }

    private fun noteFits(
        widthDp: Float,
        mini: Boolean,
        scale: Float,
        fontScale: Float,
        note: Note,
        text: OverviewText,
    ): Boolean {
        val room = widthDp - if (mini) 26f else 28f
        val value = when (note) {
            Note.ONE_LINE -> text.note
            Note.TWO_LINES -> text.noteDetail // the title may ellipsize (a long bill name)
            Note.SHORT -> text.noteShort
            Note.NONE -> return true
        }
        return value.isNotEmpty() && textWidth(value, max(10f, 11f * scale) * fontScale) <= room
    }

    // ---- Budgets -------------------------------------------------------------

    // Measured from the layouts (fontScale 1): root padding 14 + 12, header line
    // 12sp (~14dp) + 8dp margin = 48dp. A row is the name line (15sp, ~18dp; the
    // percentage sits on it), a 6dp gap and the 10dp bar = ~34dp.
    private const val BD_CHROME_H = 48f
    private const val BD_SAFETY = 4f        // launchers round sizes; never plan to the last dp
    private const val BD_ROW_H = 46f        // one row at scale 1: content plus a little air
    private const val BD_AIR_H = 6f         // air a row can give up so one more row fits
    private const val BD_TEXT_H = 28f       // the name line and the bar at scale 1 (both scale)
    private const val BD_FIXED_H = 6f       // the gap between them (does not scale)

    // The stacked row adds a status line (~16dp) and its 2dp gap.
    private const val BD_STACKED_ROW_H = 62f
    private const val BD_STACKED_TEXT_H = 44f
    private const val BD_STACKED_FIXED_H = 8f

    /** Height of one row's content (without padding) at [scale]. */
    fun budgetContentHeight(scale: Float, stacked: Boolean = false): Float =
        if (stacked) BD_STACKED_TEXT_H * scale + BD_STACKED_FIXED_H else BD_TEXT_H * scale + BD_FIXED_H

    /** Total height the Budgets widget needs for [rows] rows laid out by [budgetsPlan]. */
    fun budgetsUsedHeight(plan: BudgetsPlan): Float =
        BD_CHROME_H + plan.rows * (budgetContentHeight(plan.scale, plan.stacked) + 2f * plan.rowPadDp)

    data class BudgetsPlan(
        /** Rows to draw (0 when there is nothing to show). */
        val rows: Int,
        val scale: Float,
        /** Top and bottom padding of each row, so a few rows sit centred, not stretched. */
        val rowPadDp: Float,
        /** Status and amount left sit under the name instead of beside it. */
        val stacked: Boolean = false,
    )

    /**
     * As many budget rows as the height holds (not a fixed number), never more
     * than [available]. Whatever the rows do not use is shared as padding, with
     * the group centred, so one budget in a tall widget is a centred, larger row
     * instead of a tiny line lost in a big card.
     *
     * Only 85% of the spare room per row becomes padding. The rest stays as free
     * space the layout centres, so a small error in these estimates (fonts differ
     * between devices) shifts the group a little instead of clipping the last row.
     */
    fun budgetsPlan(widthDp: Float, heightDp: Float, available: Int, stacked: Boolean = false): BudgetsPlan {
        if (available <= 0) return BudgetsPlan(0, 1f, 0f)
        val base = if (stacked) BD_STACKED_ROW_H else BD_ROW_H
        val avail = max(base, heightDp - BD_CHROME_H - BD_SAFETY)
        val fit = max(1, (avail / (base - BD_AIR_H)).toInt())
        val rows = min(available, fit)
        val s = scale(widthDp, heightDp, 250f, BD_CHROME_H + BD_SAFETY + rows * base, lo = 0.9f, hi = 1.4f)
        val rowH = min(avail / rows, base * s * 1.25f)
        val pad = clamp((rowH - budgetContentHeight(s, stacked)) / 2f * 0.85f, 0f, 40f)
        return BudgetsPlan(rows, s, pad, stacked)
    }

    /** The texts of one budget row; [chip] is empty when the budget is on track. */
    data class BudgetText(val name: String, val chip: String, val left: String, val pct: String)

    /** Whether the row fits on one line with the whole name, with or without the amount left. */
    fun budgetFitsInline(widthDp: Float, scale: Float, fontScale: Float, row: BudgetText, showLeft: Boolean): Boolean {
        val sp = scale * fontScale
        var need = textWidth(row.name, 15f * sp) + 8f + max(30f, textWidth(row.pct, 13f * sp))
        if (row.chip.isNotEmpty()) need += textWidth(row.chip, 11f * sp) + 18f
        if (showLeft) need += textWidth(row.left, 12f * sp) + 8f
        return need <= widthDp - 32f
    }

    data class BudgetsList(val plan: BudgetsPlan, val showLeft: Boolean)

    /**
     * How the list draws its rows, so names are not cut short:
     *  1. one line with everything, when every shown row fits;
     *  2. else stacked, when that costs no rows;
     *  3. else one line without the amount left, when the names then fit;
     *  4. else stacked with fewer rows (the list is most-used first).
     * A widget too short for one stacked row keeps the single line.
     */
    fun budgetsList(widthDp: Float, heightDp: Float, fontScale: Float, rows: List<BudgetText>): BudgetsList {
        val inline = budgetsPlan(widthDp, heightDp, rows.size)
        fun fits(left: Boolean) = rows.take(inline.rows)
            .all { budgetFitsInline(widthDp, inline.scale, fontScale, it, left) }

        val wide = budgetsShowLeft(widthDp)
        if (wide && fits(true)) return BudgetsList(inline, true)

        val stacked = budgetsPlan(widthDp, heightDp, rows.size, stacked = true)
        val room = heightDp >= BD_CHROME_H + BD_SAFETY + BD_STACKED_ROW_H
        if (room && stacked.rows >= inline.rows) return BudgetsList(stacked, true)
        if (fits(false) || !room) return BudgetsList(inline, false)
        return BudgetsList(stacked, true)
    }

    enum class BudgetsKind { LIST, STRIP, TINY, HERO }

    /**
     * Which Budgets layout suits this size ([contentHeightDp] is already divided by the font
     * scale). Below 230dp wide the amount left no longer fits beside the name, so narrow
     * layouts drop it (the list) or give it its own line (the card).
     *  - STRIP (4 x 1): the most-used budget as one row, no header;
     *  - TINY  (2 x 1): the same, without the amount left;
     *  - HERO  (2 x 2): one budget as a card: name, big percentage, bar, amount left;
     *  - LIST  (everything else): as many rows as fit.
     */
    fun budgetsKind(widthDp: Float, contentHeightDp: Float): BudgetsKind {
        val narrow = widthDp < 230f
        return when {
            contentHeightDp < 110f -> if (narrow) BudgetsKind.TINY else BudgetsKind.STRIP
            narrow && contentHeightDp < 125f -> BudgetsKind.TINY
            narrow && contentHeightDp < 190f -> BudgetsKind.HERO
            else -> BudgetsKind.LIST
        }
    }

    /** Narrow widgets hide the amount left in the list rows. */
    fun budgetsShowLeft(widthDp: Float): Boolean = widthDp >= 230f

    data class BudgetsGlance(val scale: Float, val padDp: Float)

    /**
     * One row, vertically centred, for STRIP / TINY. As in the list, only 85% of the spare
     * height becomes padding, so an estimate that is a little off shifts the row instead of
     * clipping it.
     */
    fun budgetsGlance(widthDp: Float, heightDp: Float): BudgetsGlance {
        val s = scale(widthDp, heightDp, 230f, 59f, 0.9f, 1.3f)
        val pad = clamp((heightDp - budgetContentHeight(s)) / 2f * 0.85f, 4f, 18f)
        return BudgetsGlance(s, pad)
    }

    /** Scale of the HERO card (text and bar), 1.0 at about 140 x 125dp. */
    fun budgetsHeroScale(widthDp: Float, heightDp: Float): Float =
        scale(widthDp, heightDp, 140f, 125f, 0.9f, 1.3f)

    // ---- Quick Add -----------------------------------------------------------

    enum class QuickAddMode { PAIR, ROW_COMPACT, ROW_LABELLED, GRID }

    /**
     * Which arrangement to use and whether it shows labels. The layouts size the buttons themselves (they
     * fill their cell); [circleDp] is the size they will come out at, used here only to decide whether the
     * labels and the grid have room, and by the tests. [labelSp] is 0 when labels are hidden.
     */
    data class QuickAddPlan(
        val mode: QuickAddMode,
        val circleDp: Float,
        val labelSp: Float,
        /**
         * The button is at its largest and the cell is taller than button + label (with a margin), so the layout
         * can keep the button at that size and centre it. Otherwise the button fills the height left over.
         */
        val roomy: Boolean = false,
    ) {
        val labels: Boolean get() = labelSp > 0f
    }

    /** Largest button (the layouts cap it at the same 72dp, so a 4 x 3 and a 4 x 4 get identical buttons). */
    private const val QA_MAX_CIRCLE = 72f
    private const val QA_MIN_CIRCLE = 28f
    /** Smallest button that still gets its label. */
    private const val QA_LABELLED_MIN_CIRCLE = 30f
    /** Narrowest column that still shows its label ("Templates" is the longest, about 5 x the text size). */
    private const val QA_LABEL_MIN_CELL = 44f
    private const val QA_LABEL_GAP = 4f
    /** Line height of the label (the layouts turn off font padding, so this is the real height) and a safety margin. */
    private const val QA_LINE_FACTOR = 1.25f
    /** Spare height, beyond a full-size button plus its label, before a cell counts as roomy (centre the group). */
    private const val QA_ROOMY_MARGIN = 6f
    private const val QA_SAFE_INSET = 4f
    /**
     * A widget this narrow cannot hold four buttons, whatever its height.
     */
    private const val QA_PAIR_ALWAYS_BELOW_WIDTH = 150f
    /**
     * Width / height below which a widget is a 2 x 1 (two buttons). Measured: a Pixel's 2 x 1
     * is about 2.1-2.4, a Samsung's 1.7; a 3 x 1 is 2.6 (Samsung) to 3.1 (Pixel) and a 4 x 1 is
     * 3.5 or more.
     */
    private const val QA_PAIR_MAX_ASPECT = 2.5f
    /** A 2 x 1 is never wider than this (a Samsung's is about 210dp); a wider, squarish one is not a pair. */
    private const val QA_PAIR_MAX_WIDTH = 240f

    /** Android accepts at most this many sizes in one responsive RemoteViews. */
    const val MAX_RESPONSIVE_SIZES = 16

    /**
     * [fixed] plus the sizes the launcher reported for this very widget. Each reported size replaces
     * the fixed entry nearest to it, so the total never exceeds [MAX_RESPONSIVE_SIZES]. The launcher
     * then finds an exact match for the widget's real size on any phone, and the fixed list is the
     * safety net if the reported sizes are missing or stale.
     */
    fun withExactSizes(
        fixed: List<Pair<Float, Float>>,
        reported: List<Pair<Float, Float>>,
    ): List<Pair<Float, Float>> {
        val out = fixed.toMutableList()
        val exact = reported
            .filter { it.first >= 40f && it.second >= 40f }
            .map { (w, h) -> Math.round(w) .toFloat() to Math.round(h).toFloat() }
            .distinct()
            .take(4)
        for (e in exact) {
            if (e in out) continue
            if (out.size >= MAX_RESPONSIVE_SIZES) {
                val nearest = out.indices.minByOrNull { i ->
                    val dx = out[i].first - e.first
                    val dy = out[i].second - e.second
                    dx * dx + dy * dy
                }!!
                out.removeAt(nearest)
            }
            out.add(e)
        }
        return out
    }

    /** Whether a widget of this size (that is not a grid) is the 2 x 1 with Expense and Income only. */
    fun quickAddIsPair(widthDp: Float, heightDp: Float): Boolean {
        val w = if (widthDp > 0f) widthDp else 250f
        val h = if (heightDp > 0f) heightDp else 110f
        return w < QA_PAIR_ALWAYS_BELOW_WIDTH || (w < QA_PAIR_MAX_WIDTH && w / h < QA_PAIR_MAX_ASPECT)
    }
    private const val QA_CELL_MARGIN = 4f
    /** Grid circles may be smaller than a row's: two rows share the height. 40dp is the floor. */
    private const val QA_GRID_MIN_CIRCLE = 42f

    /**
     * Height / width from which the widget is a grid. A phone's 4 x 1 is ~0.25-0.35 (a row),
     * its 4 x 2 is ~0.45-0.65 (a grid). A wide tablet widget (a phone at small screen zoom is up to ~440dp for 4 cells) needs to be taller before a grid
     * suits it, so there a row stays a row for longer.
     */
    private fun gridMinAspect(widthDp: Float): Float = if (widthDp <= 480f) 0.4f else 0.6f

    private fun labelBlock(sp: Float, fontScale: Float) = ceil(sp * fontScale * QA_LINE_FACTOR) + QA_LABEL_GAP

    /**
     * The button size and text size for a column [cellW] wide with [availH] of height for the button plus
     * its label, or null when the label cannot be shown (the column is too narrow, or the height is too
     * small for a button of at least [QA_LABELLED_MIN_CIRCLE]). The button gets exactly what the label
     * leaves, so nothing can overflow, and it never grows past [QA_MAX_CIRCLE].
     */
    private fun fitLabelled(
        cellW: Float,
        availH: Float,
        fs: Float,
        longestLabel: String = "Templates",
    ): Triple<Float, Float, Boolean>? {
        if (cellW < QA_LABEL_MIN_CELL) return null
        val labelEm = max(5.2f, textWidth(longestLabel, 1f))
        val spFit = clamp((cellW - 4f) / labelEm, 10f, 15f)
        var sp = min(13f, spFit)
        repeat(3) {
            val d = clamp(min(cellW - QA_CELL_MARGIN, availH - labelBlock(sp, fs)), QA_MIN_CIRCLE, QA_MAX_CIRCLE)
            sp = min(clamp(d * 0.23f, 10f, 15f), spFit)
        }
        val room = availH - labelBlock(sp, fs)
        if (room < QA_LABELLED_MIN_CIRCLE) return null
        val d = clamp(min(cellW - QA_CELL_MARGIN, room), QA_MIN_CIRCLE, QA_MAX_CIRCLE)
        // The tall layouts draw the button at min(72dp, cell width); roomy when the cell is taller than that plus
        // the label (and a margin), so nothing can be cut off.
        return Triple(d, sp, room >= min(QA_MAX_CIRCLE, cellW) + QA_ROOMY_MARGIN)
    }

    /**
     * Picks the arrangement. Every arrangement shows its labels whenever the text physically fits; only a
     * widget too short or too narrow for even a small button plus its label falls back to icons only.
     *  - PAIR: only Expense and Income, for a 2 x 1;
     *  - ROW_LABELLED / ROW_COMPACT: four across (icons only when no label fits);
     *  - GRID: 2 x 2, from about a 4 x 2 up, where a single row would leave the height empty.
     * The label's height is reserved first and the button takes the rest, so the layout never overflows.
     */
    fun quickAdd(
        widthDp: Float,
        heightDp: Float,
        fontScale: Float,
        longestLabel: String = "Templates",
    ): QuickAddPlan {
        val w = if (widthDp > 0f) widthDp else 250f
        val h = if (heightDp > 0f) heightDp else 110f
        val fs = if (fontScale > 0f) fontScale else 1f
        // A launcher may inset the widget a little: plan for slightly less than it reports.
        val hs = max(h - QA_SAFE_INSET, 1f)

        // --- 2 x 2 grid (padding 8 across, 6 down)
        val cellW = (w - 16f) / 2f
        val grid = fitLabelled(cellW, (hs - 12f) / 2f, fs, longestLabel)
        val gridShape = h >= w * gridMinAspect(w)
        if (grid != null && gridShape && grid.first >= QA_GRID_MIN_CIRCLE) {
            return QuickAddPlan(QuickAddMode.GRID, grid.first, grid.second, grid.third)
        }

        // --- 2 x 1: Expense and Income only (padding 8 across, 4 down)
        if (quickAddIsPair(w, h)) {
            val cellP = (w - 16f) / 2f
            fitLabelled(cellP, hs - 12f, fs, longestLabel)?.let { return QuickAddPlan(QuickAddMode.PAIR, it.first, it.second, it.third) }
            val dP = clamp(min(cellP - QA_CELL_MARGIN, h - 12f), QA_MIN_CIRCLE, QA_MAX_CIRCLE)
            return QuickAddPlan(QuickAddMode.PAIR, dP, 0f)
        }

        // --- one row of four (labelled: padding 6 across, 4 down)
        fitLabelled((w - 12f) / 4f, hs - 12f, fs, longestLabel)?.let { return QuickAddPlan(QuickAddMode.ROW_LABELLED, it.first, it.second, it.third) }
        val cellC = (w - 16f) / 4f
        val dC = clamp(min(cellC - QA_CELL_MARGIN, h - 12f), QA_MIN_CIRCLE, QA_MAX_CIRCLE)
        return QuickAddPlan(QuickAddMode.ROW_COMPACT, dC, 0f)
    }

}
