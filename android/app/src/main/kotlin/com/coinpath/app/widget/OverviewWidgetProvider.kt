package com.coinpath.app.widget

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews
import org.json.JSONObject
import com.coinpath.app.R
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * Total balance, this month's income and spending, next bill. The layout follows the size
 * (see WidgetSizing.overviewKind): 2 x 1 and 4 x 1 are single-line glances; about 4 x 2 is
 * the compact layout; anything taller (and a 2 x 2) is the full layout, whose optional
 * rows (captions, next bill, net) appear only when they fit, never clipped.
 */
class OverviewWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        WidgetRefreshReceiver.schedule(context)
        appWidgetIds.forEach {
            render(context, appWidgetManager, it, widgetData, appWidgetManager.getAppWidgetOptions(it))
        }
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle,
    ) {
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
        // Use the options this callback delivers: re-reading them right after a resize can return the old size.
        render(context, appWidgetManager, appWidgetId, HomeWidgetPlugin.getData(context), newOptions)
    }

    private fun render(
        context: Context,
        mgr: AppWidgetManager,
        id: Int,
        prefs: SharedPreferences,
        options: Bundle,
    ) {
        val snap = WidgetData.read(prefs)
        val sizes = WidgetSizing.withExactSizes(WidgetSizing.OVERVIEW_SIZES, WidgetData.reportedSizes(options))
        val views = ResponsiveViews.sized(sizes) { w, h ->
            build(context, snap, w, h)
        } ?: run {
            // Android 11 and older: one layout for the size the launcher reports.
            val (w, h) = WidgetData.sizeDp(context, options)
            build(context, snap, w, h)
        }
        mgr.updateAppWidget(id, views)
    }

    private fun build(context: Context, snap: JSONObject?, widthDp: Int, rawHeightDp: Int): RemoteViews {
        val heightDp = WidgetData.contentHeightDp(context, rawHeightDp)
        val kind = WidgetSizing.overviewKind(widthDp.toFloat(), heightDp.toFloat())
        if (kind == WidgetSizing.OverviewKind.TINY || kind == WidgetSizing.OverviewKind.STRIP) {
            return buildGlance(context, snap, kind, widthDp, heightDp)
        }
        val narrow = widthDp < 180
        // Height budget (dp): padding 20 + header 34 + balance 48 + pills 64 (46 without
        // captions) = 166 (148). Note line +27, net row +20. Each optional part appears
        // only when it fits with a little slack, otherwise it is dropped, never clipped.
        val short = heightDp < 170   // tight: figures only, no pill captions
        // Two rows (about 110-150dp, wide): a dedicated compact layout, so 4 x 2 always fits.
        val mini = kind == WidgetSizing.OverviewKind.MINI

        // Colours come from res/values and res/values-night, so the widget follows the
        // PHONE's light/dark setting (like every other widget), not the app's own theme.
        val v = RemoteViews(
            context.packageName,
            if (mini) R.layout.cp_widget_overview_mini else R.layout.cp_widget_overview,
        )
        v.setOnClickPendingIntent(R.id.cp_ov_root, WidgetData.link(context, WidgetData.LINK_HOME))
        v.setOnClickPendingIntent(R.id.cp_ov_add, WidgetData.link(context, WidgetData.LINK_ADD_EXPENSE))
        // Narrow (about 2 wide): the button keeps its "+" and drops the word.
        v.setViewVisibility(R.id.cp_ov_add_label, if (narrow) View.GONE else View.VISIBLE)

        if (snap == null) {
            // Nothing written yet (fresh install of the widget, app not opened).
            v.setTextViewText(R.id.cp_ov_balance, "—")
            v.setViewVisibility(R.id.cp_ov_balance_neg, View.GONE)
            v.setViewVisibility(R.id.cp_ov_row, View.GONE)
            v.setTextViewText(R.id.cp_ov_note, context.getString(R.string.cp_open_to_load))
            v.setViewVisibility(R.id.cp_ov_note, if (heightDp >= NOTE_MIN_DP) View.VISIBLE else View.GONE)
            applyScale(context, v, widthDp, heightDp, mini, narrow, narrow, short, heightDp >= NOTE_MIN_DP, false, false, "—", "—", "")
            return v
        }

        // Balance. Two views (normal / negative) toggled by visibility so the
        // red comes from an XML colour and survives a dark-mode flip.
        val balance = snap.optJSONObject("balance")
        val text = balance?.optString("text", "—") ?: "—"
        val negative = balance?.optBoolean("negative", false) ?: false
        v.setTextViewText(R.id.cp_ov_balance, text)
        v.setTextViewText(R.id.cp_ov_balance_neg, text)
        v.setViewVisibility(R.id.cp_ov_balance, if (negative) View.GONE else View.VISIBLE)
        v.setViewVisibility(R.id.cp_ov_balance_neg, if (negative) View.VISIBLE else View.GONE)

        // This month. If the month changed since the app last wrote, the totals
        // belong to the previous month: show a dash and say so.
        val month = snap.optJSONObject("month")
        val monthIsCurrent = month?.optString("key") == WidgetData.currentMonthKey()
        val label = month?.optString("label").orEmpty()
        v.setViewVisibility(R.id.cp_ov_row, View.VISIBLE)
        val incomeLabel = context.getString(R.string.cp_income_month, label)
        val expenseLabel = context.getString(R.string.cp_expense_month, label)
        v.setTextViewText(R.id.cp_ov_income_label, incomeLabel)
        v.setTextViewText(R.id.cp_ov_expense_label, expenseLabel)
        val incomeText = if (monthIsCurrent) month?.optString("income", "—") ?: "—" else "—"
        val expenseText = if (monthIsCurrent) month?.optString("expense", "—") ?: "—" else "—"
        v.setTextViewText(R.id.cp_ov_income, incomeText)
        v.setTextViewText(R.id.cp_ov_expense, expenseText)
        val caption = if (short) View.GONE else View.VISIBLE
        v.setViewVisibility(R.id.cp_ov_income_label, caption)
        v.setViewVisibility(R.id.cp_ov_expense_label, caption)

        // Note line: stale month > next bill > nothing.
        var note: String? = null
        if (!monthIsCurrent) {
            note = context.getString(R.string.cp_new_month)
        } else {
            val bill = snap.optJSONObject("nextBill")
            if (bill != null) {
                val days = bill.optLong("dueEpochDay", Long.MIN_VALUE) - WidgetData.todayEpochDay()
                if (days in 0..WidgetData.BILL_LOOKAHEAD_DAYS) {
                    note = context.getString(
                        R.string.cp_next_bill,
                        bill.optString("name"),
                        WidgetData.daysLabel(context, days),
                        bill.optString("amount"),
                    )
                }
            }
        }
        val noteShown = note != null && (!monthIsCurrent || (heightDp >= NOTE_MIN_DP && !narrow))
        if (noteShown) {
            v.setTextViewText(R.id.cp_ov_note, note)
            v.setViewVisibility(R.id.cp_ov_note, View.VISIBLE)
        } else {
            v.setViewVisibility(R.id.cp_ov_note, View.GONE)
        }

        // Spare height: the month's net, in the middle. Two views toggled by
        // visibility so the green/red come from XML colours (dark-mode safe).
        // The bill note is more actionable, so the net row only appears when
        // both fit.
        val net = month?.optString("net").orEmpty()
        val netMinDp = if (noteShown) NET_WITH_NOTE_MIN_DP else NET_MIN_DP
        val fontScale = context.resources.configuration.fontScale
        val netLabel = context.getString(R.string.cp_net_month, label)
        val netRow = if (monthIsCurrent && net.isNotEmpty() && !mini && heightDp >= netMinDp) {
            val s = WidgetSizing.overviewScale(
                widthDp.toFloat(), heightDp.toFloat(), mini, narrow, short, noteShown, true,
            )
            WidgetSizing.overviewNetRow(
                widthDp.toFloat(), (heightDp - netMinDp).toFloat(), s, fontScale, netLabel, net,
            )
        } else {
            WidgetSizing.NetRow.HIDDEN
        }
        val showNet = netRow != WidgetSizing.NetRow.HIDDEN
        val netStacked = netRow == WidgetSizing.NetRow.STACKED
        v.setViewVisibility(R.id.cp_ov_net_row, if (showNet) View.VISIBLE else View.GONE)
        if (!mini) {
            v.setViewVisibility(R.id.cp_ov_net_label_top, if (netStacked) View.VISIBLE else View.GONE)
        }
        if (showNet) {
            val netNegative = month?.optBoolean("netNegative", false) ?: false
            v.setViewVisibility(R.id.cp_ov_net_label, if (netStacked) View.GONE else View.VISIBLE)
            v.setTextViewText(R.id.cp_ov_net_label, netLabel)
            if (!mini) v.setTextViewText(R.id.cp_ov_net_label_top, netLabel)
            v.setTextViewText(R.id.cp_ov_net_pos, net)
            v.setTextViewText(R.id.cp_ov_net_neg, net)
            v.setViewVisibility(R.id.cp_ov_net_pos, if (netNegative) View.GONE else View.VISIBLE)
            v.setViewVisibility(R.id.cp_ov_net_neg, if (netNegative) View.VISIBLE else View.GONE)
        }

        // Two pills only when both fit in full; otherwise spending alone, on the whole row.
        val pairScale = WidgetSizing.overviewScale(
            widthDp.toFloat(), heightDp.toFloat(), mini, narrow, short, noteShown, showNet, netStacked,
        )
        val single = narrow || !WidgetSizing.overviewPillsFit(
            widthDp.toFloat(), mini, pairScale, fontScale,
            listOf(incomeText, expenseText),
            if (mini || short) emptyList() else listOf(incomeLabel, expenseLabel),
        )
        v.setViewVisibility(R.id.cp_ov_income_col, if (single) View.GONE else View.VISIBLE)

        applyScale(
            context, v, widthDp, heightDp, mini, narrow, single, short, noteShown, showNet, netStacked,
            incomeText, expenseText, net,
        )
        return v
    }

    /**
     * 2 x 1 and 4 x 1: label and balance only (4 x 1 adds the "+ Expense" button). The balance
     * auto-sizes to its box, which is sized to what is left after the label. A negative
     * balance uses the red twin view, so the colour comes from XML and survives a dark-mode flip.
     */
    private fun buildGlance(
        context: Context,
        snap: JSONObject?,
        kind: WidgetSizing.OverviewKind,
        widthDp: Int,
        heightDp: Int,
    ): RemoteViews {
        val strip = kind == WidgetSizing.OverviewKind.STRIP
        val v = RemoteViews(
            context.packageName,
            if (strip) R.layout.cp_widget_overview_strip else R.layout.cp_widget_overview_tiny,
        )
        v.setOnClickPendingIntent(R.id.cp_ov_root, WidgetData.link(context, WidgetData.LINK_HOME))

        val balance = snap?.optJSONObject("balance")
        val text = balance?.optString("text", "—") ?: "—"
        val negative = balance?.optBoolean("negative", false) ?: false
        v.setTextViewText(R.id.cp_ov_balance, text)
        v.setTextViewText(R.id.cp_ov_balance_neg, text)
        v.setViewVisibility(R.id.cp_ov_balance, if (negative) View.GONE else View.VISIBLE)
        v.setViewVisibility(R.id.cp_ov_balance_neg, if (negative) View.VISIBLE else View.GONE)

        val plan = WidgetSizing.overviewGlance(kind, widthDp.toFloat(), heightDp.toFloat())
        v.setViewVisibility(R.id.cp_ov_label, if (plan.showLabel) View.VISIBLE else View.GONE)
        WidgetScaling.text(v, R.id.cp_ov_label, plan.labelSp, 1f)
        WidgetScaling.box(v, R.id.cp_ov_balance_box, heightDp = plan.boxDp)

        if (strip) {
            v.setOnClickPendingIntent(R.id.cp_ov_add, WidgetData.link(context, WidgetData.LINK_ADD_EXPENSE))
            // Narrower than ~250dp the button keeps its "+" and drops the word.
            v.setViewVisibility(R.id.cp_ov_add_label, if (widthDp >= 250) View.VISIBLE else View.GONE)
        }
        return v
    }

    /**
     * Grows the content to use the space the widget really has (see WidgetSizing).
     * Scale is 1.0 at the size the XML was designed for, so that look is unchanged.
     * Text and the pill padding scale everywhere; element sizes (balance box,
     * button, glyphs) scale on Android 12+ and keep their XML size before that.
     * The balance text itself is auto-sized to its box, so it follows the box.
     */
    private fun applyScale(
        context: Context,
        v: RemoteViews,
        widthDp: Int,
        heightDp: Int,
        mini: Boolean,
        narrow: Boolean,
        single: Boolean,
        short: Boolean,
        noteShown: Boolean,
        netShown: Boolean,
        netStacked: Boolean,
        incomeText: String,
        expenseText: String,
        netText: String,
    ) {
        val s = WidgetSizing.overviewScale(
            widthDp.toFloat(), heightDp.toFloat(), mini, narrow, short, noteShown, netShown, netStacked,
        )
        val grow = maxOf(1f, s) // the button and glyphs never shrink below their tap-friendly size
        val valueSp = if (mini) 15f else 17f

        WidgetScaling.text(v, R.id.cp_ov_label, 12f, s)
        WidgetScaling.text(v, R.id.cp_ov_add_label, 12f, s)
        WidgetScaling.text(v, R.id.cp_ov_income_label, 11f, s)
        WidgetScaling.text(v, R.id.cp_ov_expense_label, 11f, s)
        // Amounts are never cut short ("RM12,34..." reads as a different amount): the
        // size shrinks until both fit their pill, and both use the same size so the
        // two pills stay visually balanced.
        // Text is in sp, so a large system font leaves proportionally less room.
        val fontScale = context.resources.configuration.fontScale
        val pillWidth = WidgetSizing.overviewPillTextWidth(widthDp.toFloat(), mini, single, s) / fontScale
        val expenseFit = WidgetSizing.fitSp(expenseText, valueSp * s, pillWidth)
        val valueFit = if (single) expenseFit // the income pill is hidden
        else minOf(WidgetSizing.fitSp(incomeText, valueSp * s, pillWidth), expenseFit)
        WidgetScaling.text(v, R.id.cp_ov_income, valueFit, 1f)
        WidgetScaling.text(v, R.id.cp_ov_expense, valueFit, 1f)
        WidgetScaling.text(v, R.id.cp_ov_net_label, 12f, s)
        if (!mini) WidgetScaling.text(v, R.id.cp_ov_net_label_top, 12f, s)
        // A stacked amount has the full row, and shrinks before it would be cut.
        val netSp = if (netStacked) {
            WidgetSizing.fitSp(netText, 15f * s, (widthDp - 28f) / fontScale)
        } else {
            15f * s
        }
        WidgetScaling.text(v, R.id.cp_ov_net_pos, netSp, 1f)
        WidgetScaling.text(v, R.id.cp_ov_net_neg, netSp, 1f)
        WidgetScaling.text(v, R.id.cp_ov_note, 11f, s)

        WidgetScaling.box(v, R.id.cp_ov_balance_box, heightDp = (if (mini) 38f else 46f) * s)
        WidgetScaling.box(v, R.id.cp_ov_add, heightDp = 34f * grow)
        WidgetScaling.box(v, R.id.cp_ov_add_icon, 16f * grow, 16f * grow)
        val arrow = (if (mini) 14f else 12f) * grow
        WidgetScaling.box(v, R.id.cp_ov_income_icon, arrow, arrow)
        WidgetScaling.box(v, R.id.cp_ov_expense_icon, arrow, arrow)

        // Full layout pills are symmetric left/right (12dp), so absolute padding is RTL-safe.
        // The mini pills are 10/8, so they keep their XML padding.
        if (!mini) {
            WidgetScaling.padding(context, v, R.id.cp_ov_income_col, 12f * s, 12f * s, 13f * s)
            WidgetScaling.padding(context, v, R.id.cp_ov_expense_col, 12f * s, 12f * s, 13f * s)
        }
    }

    private companion object {
        // Optional-row switch points, in dp of content height (already divided by font scale).
        // Which LAYOUT is used (2 x 1, 4 x 1, compact, full) is WidgetSizing.overviewKind.
        const val NOTE_MIN_DP = 195
        const val NET_MIN_DP = 205
        const val NET_WITH_NOTE_MIN_DP = 235
    }
}
