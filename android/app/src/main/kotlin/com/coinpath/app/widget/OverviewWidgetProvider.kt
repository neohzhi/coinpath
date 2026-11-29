package com.coinpath.app.widget

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews
import com.coinpath.app.R
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * 4 x 2. Total balance, this month's income and spending, next bill.
 * Shrinks gracefully: below ~180dp wide it shows balance + spending only,
 * below ~100dp tall it drops the note line.
 */
class OverviewWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        appWidgetIds.forEach { render(context, appWidgetManager, it, widgetData) }
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle,
    ) {
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
        render(context, appWidgetManager, appWidgetId, HomeWidgetPlugin.getData(context))
    }

    private fun render(
        context: Context,
        mgr: AppWidgetManager,
        id: Int,
        prefs: SharedPreferences,
    ) {
        val snap = WidgetData.read(prefs)
        val options = mgr.getAppWidgetOptions(id)
        val widthDp = WidgetData.sizeDp(context, options).first
        val heightDp = WidgetData.contentHeightDp(context, options)
        val narrow = widthDp < 180
        // Height budget (dp): padding 20 + header 34 + balance 48 + pills 64 (46 without
        // captions) = 166 (148). Note line +27, net row +20. Each optional part appears
        // only when it fits with a little slack, otherwise it is dropped, never clipped.
        val short = heightDp < 170   // tight: figures only, no pill captions
        // Two rows (about 110dp): a dedicated compact layout, so 4 x 2 always fits.
        val mini = heightDp < MINI_BELOW_DP

        val v = RemoteViews(
            context.packageName,
            when (WidgetData.theme(snap)) {
                "light" -> if (mini) R.layout.cp_widget_overview_mini_light else R.layout.cp_widget_overview_light
                "dark" -> if (mini) R.layout.cp_widget_overview_mini_dark else R.layout.cp_widget_overview_dark
                else -> if (mini) R.layout.cp_widget_overview_mini else R.layout.cp_widget_overview
            },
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
            mgr.updateAppWidget(id, v)
            return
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
        v.setTextViewText(R.id.cp_ov_income_label, context.getString(R.string.cp_income_month, label))
        v.setTextViewText(R.id.cp_ov_expense_label, context.getString(R.string.cp_expense_month, label))
        v.setTextViewText(R.id.cp_ov_income, if (monthIsCurrent) month?.optString("income", "—") ?: "—" else "—")
        v.setTextViewText(R.id.cp_ov_expense, if (monthIsCurrent) month?.optString("expense", "—") ?: "—" else "—")
        v.setViewVisibility(R.id.cp_ov_income_col, if (narrow) View.GONE else View.VISIBLE)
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
        val noteShown = note != null && heightDp >= NOTE_MIN_DP && (!narrow || !monthIsCurrent)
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
        val showNet = monthIsCurrent && net.isNotEmpty() &&
            heightDp >= (if (noteShown) NET_WITH_NOTE_MIN_DP else NET_MIN_DP)
        v.setViewVisibility(R.id.cp_ov_net_row, if (showNet) View.VISIBLE else View.GONE)
        if (showNet) {
            val netNegative = month?.optBoolean("netNegative", false) ?: false
            v.setTextViewText(R.id.cp_ov_net_label, context.getString(R.string.cp_net_month, label))
            v.setTextViewText(R.id.cp_ov_net_pos, net)
            v.setTextViewText(R.id.cp_ov_net_neg, net)
            v.setViewVisibility(R.id.cp_ov_net_pos, if (netNegative) View.GONE else View.VISIBLE)
            v.setViewVisibility(R.id.cp_ov_net_neg, if (netNegative) View.VISIBLE else View.GONE)
        }

        mgr.updateAppWidget(id, v)
    }

    private companion object {
        const val MINI_BELOW_DP = 150
        const val NOTE_MIN_DP = 195
        const val NET_MIN_DP = 205
        const val NET_WITH_NOTE_MIN_DP = 235
    }
}
