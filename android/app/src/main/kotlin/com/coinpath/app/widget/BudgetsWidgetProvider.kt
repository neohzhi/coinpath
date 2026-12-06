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
 * Budgets, most-used first, each with a progress bar. The rows are added at
 * runtime, so the widget shows as many as its current size has room for (the
 * app writes up to WidgetSnapshotBuilder.maxBudgets). Whatever space the rows
 * do not need is shared as padding with the group centred, so a single budget
 * in a tall widget is one larger, centred row rather than a tiny line.
 */
class BudgetsWidgetProvider : HomeWidgetProvider() {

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
        val views = ResponsiveViews.sized(WidgetSizing.BUDGETS_SIZES) { w, h ->
            build(context, snap, w, h)
        } ?: run {
            // Android 11 and older: one layout for the size the launcher reports.
            val (w, h) = WidgetData.sizeDp(context, mgr.getAppWidgetOptions(id))
            build(context, snap, w, h)
        }
        mgr.updateAppWidget(id, views)
    }

    private fun build(context: Context, snap: JSONObject?, widthDp: Int, rawHeightDp: Int): RemoteViews {
        val heightDp = WidgetData.contentHeightDp(context, rawHeightDp)

        // Colours come from res/values and res/values-night: the widget follows the
        // PHONE's light/dark setting, not the app's own theme.
        val v = RemoteViews(context.packageName, R.layout.cp_widget_budgets)
        v.setOnClickPendingIntent(R.id.cp_bd_root, WidgetData.link(context, WidgetData.LINK_BUDGETS))

        // The launcher may re-apply this update onto the view it already shows, so
        // always clear the rows first; otherwise they would pile up.
        v.removeAllViews(R.id.cp_bd_rows)
        v.setViewVisibility(R.id.cp_bd_rows, View.VISIBLE)
        v.setViewVisibility(R.id.cp_bd_empty, View.GONE)
        v.setTextViewText(R.id.cp_bd_count, "")

        if (snap == null) {
            v.setTextViewText(R.id.cp_bd_empty, context.getString(R.string.cp_open_to_load))
            showEmptyMessage(v)
            return v
        }

        val count = snap.optInt("budgetCount", 0)
        val budgets = snap.optJSONArray("budgets")
        if (count == 0 || budgets == null || budgets.length() == 0) {
            v.setTextViewText(R.id.cp_bd_empty, context.getString(R.string.cp_no_budgets))
            showEmptyMessage(v)
            return v
        }
        v.setTextViewText(
            R.id.cp_bd_count,
            if (count == 1) context.getString(R.string.cp_one_budget)
            else context.getString(R.string.cp_n_budgets, count),
        )

        val plan = WidgetSizing.budgetsPlan(widthDp.toFloat(), heightDp.toFloat(), budgets.length())
        val s = plan.scale
        val rowLayout = R.layout.cp_widget_budget_row

        val today = WidgetData.todayEpochDay()
        for (i in 0 until plan.rows) {
            val b = budgets.getJSONObject(i)
            // The budget's period ended after the app last wrote: don't show
            // last period's numbers as if they were current.
            val stale = b.optLong("endEpochDay", Long.MAX_VALUE) <= today
            val state = if (stale) "ok" else b.optString("state", "ok")
            val pct = if (stale) 0 else b.optInt("pct", 0).coerceIn(0, 100)

            val row = RemoteViews(context.packageName, rowLayout)
            row.setTextViewText(R.id.cp_bd_name, b.optString("name"))
            row.setTextViewText(R.id.cp_bd_pct, if (stale) "" else "$pct%")
            row.setTextViewText(
                R.id.cp_bd_left,
                if (stale) context.getString(R.string.cp_new_period) else b.optString("left"),
            )
            row.setViewVisibility(R.id.cp_bd_chip_near, if (state == "near") View.VISIBLE else View.GONE)
            row.setViewVisibility(R.id.cp_bd_chip_over, if (state == "over") View.VISIBLE else View.GONE)
            row.setViewVisibility(R.id.cp_bd_bar_ok, if (state == "ok") View.VISIBLE else View.GONE)
            row.setViewVisibility(R.id.cp_bd_bar_near, if (state == "near") View.VISIBLE else View.GONE)
            row.setViewVisibility(R.id.cp_bd_bar_over, if (state == "over") View.VISIBLE else View.GONE)
            row.setProgressBar(R.id.cp_bd_bar_ok, 100, pct, false)
            row.setProgressBar(R.id.cp_bd_bar_near, 100, pct, false)
            row.setProgressBar(R.id.cp_bd_bar_over, 100, pct, false)

            WidgetScaling.text(row, R.id.cp_bd_name, 15f, s)
            WidgetScaling.text(row, R.id.cp_bd_pct, 13f, s)
            WidgetScaling.text(row, R.id.cp_bd_left, 12f, s)
            WidgetScaling.text(row, R.id.cp_bd_chip_near, 11f, s)
            WidgetScaling.text(row, R.id.cp_bd_chip_over, 11f, s)
            // Bars use an exact 10dp height, so they grow with the row on Android 12+.
            for (bar in intArrayOf(R.id.cp_bd_bar_ok, R.id.cp_bd_bar_near, R.id.cp_bd_bar_over)) {
                WidgetScaling.box(row, bar, heightDp = 10f * s)
            }
            WidgetScaling.padding(context, row, R.id.cp_bd_item, 0f, plan.rowPadDp, plan.rowPadDp)

            v.addView(R.id.cp_bd_rows, row)
        }

        WidgetScaling.text(v, R.id.cp_bd_title, 12f, s)
        WidgetScaling.text(v, R.id.cp_bd_count, 12f, s)
        WidgetScaling.text(v, R.id.cp_bd_empty, 13f, s)

        return v
    }

    /**
     * The message fills all the space under the header, centred. The (empty) rows
     * container also has weight 1, so it must be hidden or the two would split the
     * height and the message would sit in the lower half.
     */
    private fun showEmptyMessage(v: RemoteViews) {
        v.setViewVisibility(R.id.cp_bd_rows, View.GONE)
        v.setViewVisibility(R.id.cp_bd_empty, View.VISIBLE)
    }
}
