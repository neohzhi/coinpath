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
 * the compact layout; anything taller (and a 2 x 2) is the full layout. Captions, next
 * bill and net appear whenever they fit (see WidgetSizing.overviewPlan), never clipped.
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

    private fun build(context: Context, snap: JSONObject?, widthDp: Int, heightDp: Int): RemoteViews {
        val locCtx = WidgetData.localizedContext(context, snap)
        val fontScale = context.resources.configuration.fontScale
        val balance = snap?.optJSONObject("balance")
        val month = snap?.optJSONObject("month")
        // If the month changed since the app last wrote, the totals belong to the
        // previous month: show a dash and say so.
        val monthIsCurrent = month?.optString("key") == WidgetData.currentMonthKey()
        val label = month?.optString("label").orEmpty()
        var text = WidgetSizing.OverviewText(
            income = if (monthIsCurrent) month?.optString("income", "—") ?: "—" else "—",
            expense = if (monthIsCurrent) month?.optString("expense", "—") ?: "—" else "—",
            incomeLabel = locCtx.getString(R.string.cp_income_month, label),
            expenseLabel = locCtx.getString(R.string.cp_expense_month, label),
            netLabel = locCtx.getString(R.string.cp_net_month, label),
            net = if (monthIsCurrent) month?.optString("net").orEmpty() else "",
        )

        // Note line: nothing written yet > stale month > next bill > none.
        val bill = snap?.optJSONObject("nextBill")
        val days = bill?.let { it.optLong("dueEpochDay", Long.MIN_VALUE) - WidgetData.todayEpochDay() }
        if (snap == null) {
            val load = locCtx.getString(R.string.cp_open_to_load)
            val open = locCtx.getString(R.string.cp_open_app)
            text = text.copy(note = load, noteShort = open)
        } else if (!monthIsCurrent) {
            text = text.copy(
                note = locCtx.getString(R.string.cp_new_month),
                noteTitle = locCtx.getString(R.string.cp_new_month_title),
                noteDetail = locCtx.getString(R.string.cp_open_to_refresh),
                noteShort = locCtx.getString(R.string.cp_open_to_refresh),
            )
        } else if (bill != null && days != null && days in 0..WidgetData.BILL_LOOKAHEAD_DAYS) {
            val name = bill.optString("name")
            val due = WidgetData.daysLabel(locCtx, days)
            val amount = bill.optString("amount")
            text = text.copy(
                note = locCtx.getString(R.string.cp_next_bill, name, due, amount),
                noteTitle = locCtx.getString(R.string.cp_next_bill_title, name),
                noteDetail = locCtx.getString(R.string.cp_next_bill_detail, due, amount),
                noteShort = locCtx.getString(R.string.cp_next_bill_short, due, amount),
            )
        }

        val plan = WidgetSizing.overviewPlan(
            widthDp.toFloat(), heightDp.toFloat(), fontScale, text, WidgetScaling.canResizeViews,
        ) ?: run {
            val kind = if (widthDp < 180) WidgetSizing.OverviewKind.TINY else WidgetSizing.OverviewKind.STRIP
            val content = WidgetData.contentHeightDp(context, heightDp)
            return buildGlance(context, locCtx, snap, kind, widthDp, content)
        }
        val mini = plan.mini
        val narrow = widthDp < 180

        // Colours come from res/values and res/values-night, so the widget follows the
        // PHONE's light/dark setting (like every other widget), not the app's own theme.
        val v = RemoteViews(
            context.packageName,
            if (mini) R.layout.cp_widget_overview_mini else R.layout.cp_widget_overview,
        )
        v.setOnClickPendingIntent(R.id.cp_ov_root, WidgetData.link(context, WidgetData.LINK_HOME))
        v.setOnClickPendingIntent(R.id.cp_ov_add, WidgetData.link(context, WidgetData.LINK_ADD_EXPENSE))
        v.setTextViewText(R.id.cp_ov_label, locCtx.getString(R.string.cp_total_balance))
        v.setTextViewText(R.id.cp_ov_add_label, locCtx.getString(R.string.cp_expense))
        v.setContentDescription(R.id.cp_ov_add, locCtx.getString(R.string.cp_add_expense_desc))
        // Narrow (about 2 wide): the button keeps its "+" and drops the word.
        v.setViewVisibility(R.id.cp_ov_add_label, if (narrow) View.GONE else View.VISIBLE)

        // Balance, and net below: two views (normal / negative) toggled by visibility so
        // the colour comes from XML and survives a dark-mode flip.
        val balanceText = balance?.optString("text", "—") ?: "—"
        val negative = balance?.optBoolean("negative", false) ?: false
        v.setTextViewText(R.id.cp_ov_balance, balanceText)
        v.setTextViewText(R.id.cp_ov_balance_neg, balanceText)
        v.setViewVisibility(R.id.cp_ov_balance, if (negative) View.GONE else View.VISIBLE)
        v.setViewVisibility(R.id.cp_ov_balance_neg, if (negative) View.VISIBLE else View.GONE)

        v.setViewVisibility(R.id.cp_ov_row, if (snap == null) View.GONE else View.VISIBLE)
        v.setTextViewText(R.id.cp_ov_income_label, text.incomeLabel)
        v.setTextViewText(R.id.cp_ov_expense_label, text.expenseLabel)
        v.setTextViewText(R.id.cp_ov_income, text.income)
        v.setTextViewText(R.id.cp_ov_expense, text.expense)
        // Captions can be hidden and the arrows are decorative: each amount says what it is.
        v.setContentDescription(R.id.cp_ov_income, "${text.incomeLabel}, ${text.income}")
        v.setContentDescription(R.id.cp_ov_expense, "${text.expenseLabel}, ${text.expense}")
        val caption = if (plan.captions) View.VISIBLE else View.GONE
        v.setViewVisibility(R.id.cp_ov_income_label, caption)
        v.setViewVisibility(R.id.cp_ov_expense_label, caption)
        v.setViewVisibility(R.id.cp_ov_income_col, if (plan.single) View.GONE else View.VISIBLE)

        val (first, second) = when (plan.note) {
            WidgetSizing.Note.NONE -> "" to ""
            WidgetSizing.Note.ONE_LINE -> text.note to ""
            WidgetSizing.Note.TWO_LINES -> text.noteTitle to text.noteDetail
            WidgetSizing.Note.SHORT -> text.noteShort to ""
        }
        v.setTextViewText(R.id.cp_ov_note, first)
        v.setTextViewText(R.id.cp_ov_note_detail, second)
        v.setViewVisibility(R.id.cp_ov_note, if (first.isEmpty()) View.GONE else View.VISIBLE)
        v.setViewVisibility(R.id.cp_ov_note_detail, if (second.isEmpty()) View.GONE else View.VISIBLE)

        val showNet = plan.net != WidgetSizing.NetRow.HIDDEN
        val stacked = plan.net == WidgetSizing.NetRow.STACKED
        v.setViewVisibility(R.id.cp_ov_net_row, if (showNet) View.VISIBLE else View.GONE)
        if (!mini) v.setViewVisibility(R.id.cp_ov_net_label_top, if (stacked) View.VISIBLE else View.GONE)
        if (showNet) {
            val netNegative = month?.optBoolean("netNegative", false) ?: false
            v.setViewVisibility(R.id.cp_ov_net_label, if (stacked) View.GONE else View.VISIBLE)
            v.setTextViewText(R.id.cp_ov_net_label, text.netLabel)
            if (!mini) v.setTextViewText(R.id.cp_ov_net_label_top, text.netLabel)
            v.setTextViewText(R.id.cp_ov_net_pos, text.net)
            v.setTextViewText(R.id.cp_ov_net_neg, text.net)
            v.setViewVisibility(R.id.cp_ov_net_pos, if (netNegative) View.GONE else View.VISIBLE)
            v.setViewVisibility(R.id.cp_ov_net_neg, if (netNegative) View.VISIBLE else View.GONE)
        }

        applyScale(context, v, widthDp, plan, text)
        return v
    }

    /**
     * 2 x 1 and 4 x 1: label and balance only (4 x 1 adds the "+ Expense" button). The balance
     * auto-sizes to its box, which is sized to what is left after the label. A negative
     * balance uses the red twin view, so the colour comes from XML and survives a dark-mode flip.
     */
    private fun buildGlance(
        context: Context,
        locCtx: Context,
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
        v.setTextViewText(R.id.cp_ov_label, locCtx.getString(R.string.cp_total_balance))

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
            v.setTextViewText(R.id.cp_ov_add_label, locCtx.getString(R.string.cp_expense))
            v.setContentDescription(R.id.cp_ov_add, locCtx.getString(R.string.cp_add_expense_desc))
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
        plan: WidgetSizing.OverviewPlan,
        text: WidgetSizing.OverviewText,
    ) {
        val s = plan.scale
        val mini = plan.mini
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
        val pillPad = WidgetSizing.overviewPillPad(widthDp.toFloat(), plan.single, s, fontScale, text.expense)
        val extra = if (mini) 0f else 2f * (12f * s - pillPad)
        val pillWidth =
            (WidgetSizing.overviewPillTextWidth(widthDp.toFloat(), mini, plan.single, s) + extra) / fontScale
        val expenseFit = WidgetSizing.fitSp(text.expense, valueSp * s, pillWidth, minSp = 10f)
        val valueFit = if (plan.single) expenseFit // the income pill is hidden
        else minOf(WidgetSizing.fitSp(text.income, valueSp * s, pillWidth, minSp = 10f), expenseFit)
        WidgetScaling.text(v, R.id.cp_ov_income, valueFit, 1f)
        WidgetScaling.text(v, R.id.cp_ov_expense, valueFit, 1f)
        WidgetScaling.text(v, R.id.cp_ov_net_label, 12f, s)
        if (!mini) WidgetScaling.text(v, R.id.cp_ov_net_label_top, 12f, s)
        // A stacked amount has the full row, and shrinks before it would be cut.
        val netSp = if (plan.net == WidgetSizing.NetRow.STACKED) {
            WidgetSizing.fitSp(text.net, 15f * s, (widthDp - 28f) / fontScale)
        } else {
            15f * s
        }
        WidgetScaling.text(v, R.id.cp_ov_net_pos, netSp, 1f)
        WidgetScaling.text(v, R.id.cp_ov_net_neg, netSp, 1f)
        WidgetScaling.text(v, R.id.cp_ov_note, 11f, s)
        WidgetScaling.text(v, R.id.cp_ov_note_detail, 11f, s)

        WidgetScaling.box(v, R.id.cp_ov_balance_box, heightDp = (if (mini) 38f else 46f) * s)
        WidgetScaling.box(v, R.id.cp_ov_add, heightDp = 34f * grow)
        WidgetScaling.box(v, R.id.cp_ov_add_icon, 16f * grow, 16f * grow)
        val arrow = (if (mini) 14f else 12f) * grow
        WidgetScaling.box(v, R.id.cp_ov_income_icon, arrow, arrow)
        WidgetScaling.box(v, R.id.cp_ov_expense_icon, arrow, arrow)

        // Full layout pills are symmetric left/right (12dp), so absolute padding is RTL-safe.
        // The mini pills are 10/8, so they keep their XML padding.
        if (!mini) {
            WidgetScaling.padding(context, v, R.id.cp_ov_income_col, pillPad, 12f * s, 13f * s)
            WidgetScaling.padding(context, v, R.id.cp_ov_expense_col, pillPad, 12f * s, 13f * s)
        }
    }

}
