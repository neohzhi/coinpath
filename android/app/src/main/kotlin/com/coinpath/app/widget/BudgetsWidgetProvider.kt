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
 * 4 x 2 .. 4 x 3. Up to three budgets, the most-used first, each with a
 * progress bar. How many rows fit is decided from the widget's current height.
 */
class BudgetsWidgetProvider : HomeWidgetProvider() {

    private val rowIds = intArrayOf(R.id.cp_bd_row1, R.id.cp_bd_row2, R.id.cp_bd_row3)
    private val nameIds = intArrayOf(R.id.cp_bd_name1, R.id.cp_bd_name2, R.id.cp_bd_name3)
    private val pctIds = intArrayOf(R.id.cp_bd_pct1, R.id.cp_bd_pct2, R.id.cp_bd_pct3)
    private val leftIds = intArrayOf(R.id.cp_bd_left1, R.id.cp_bd_left2, R.id.cp_bd_left3)
    private val chipNearIds = intArrayOf(R.id.cp_bd_chip_near1, R.id.cp_bd_chip_near2, R.id.cp_bd_chip_near3)
    private val chipOverIds = intArrayOf(R.id.cp_bd_chip_over1, R.id.cp_bd_chip_over2, R.id.cp_bd_chip_over3)
    private val barOkIds = intArrayOf(R.id.cp_bd_bar_ok1, R.id.cp_bd_bar_ok2, R.id.cp_bd_bar_ok3)
    private val barNearIds = intArrayOf(R.id.cp_bd_bar_near1, R.id.cp_bd_bar_near2, R.id.cp_bd_bar_near3)
    private val barOverIds = intArrayOf(R.id.cp_bd_bar_over1, R.id.cp_bd_bar_over2, R.id.cp_bd_bar_over3)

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
        // Padding 26dp + header ~ 26dp; a row needs ~ 46dp. Rows then share the
        // leftover height evenly (layout_weight), so nothing is left blank.
        val fit = WidgetSizing.budgetRowsThatFit(heightDp.toFloat())

        val v = RemoteViews(
            context.packageName,
            when (WidgetData.theme(snap)) {
                "light" -> R.layout.cp_widget_budgets_light
                "dark" -> R.layout.cp_widget_budgets_dark
                else -> R.layout.cp_widget_budgets
            },
        )
        v.setOnClickPendingIntent(R.id.cp_bd_root, WidgetData.link(context, WidgetData.LINK_BUDGETS))

        for (i in 0..2) v.setViewVisibility(rowIds[i], View.GONE)
        v.setViewVisibility(R.id.cp_bd_empty, View.GONE)
        v.setTextViewText(R.id.cp_bd_count, "")

        if (snap == null) {
            v.setTextViewText(R.id.cp_bd_empty, context.getString(R.string.cp_open_to_load))
            v.setViewVisibility(R.id.cp_bd_empty, View.VISIBLE)
            mgr.updateAppWidget(id, v)
            return
        }

        val count = snap.optInt("budgetCount", 0)
        val budgets = snap.optJSONArray("budgets")
        if (count == 0 || budgets == null || budgets.length() == 0) {
            v.setTextViewText(R.id.cp_bd_empty, context.getString(R.string.cp_no_budgets))
            v.setViewVisibility(R.id.cp_bd_empty, View.VISIBLE)
            mgr.updateAppWidget(id, v)
            return
        }
        v.setTextViewText(
            R.id.cp_bd_count,
            if (count == 1) context.getString(R.string.cp_one_budget)
            else context.getString(R.string.cp_n_budgets, count),
        )

        val today = WidgetData.todayEpochDay()
        val shown = minOf(budgets.length(), fit, 3)
        for (i in 0 until shown) {
            val b = budgets.getJSONObject(i)
            // The budget's period ended after the app last wrote: don't show
            // last period's numbers as if they were current.
            val stale = b.optLong("endEpochDay", Long.MAX_VALUE) <= today
            val state = if (stale) "ok" else b.optString("state", "ok")
            val pct = if (stale) 0 else b.optInt("pct", 0).coerceIn(0, 100)

            v.setViewVisibility(rowIds[i], View.VISIBLE)
            v.setTextViewText(nameIds[i], b.optString("name"))
            v.setTextViewText(pctIds[i], if (stale) "" else "$pct%")
            v.setTextViewText(
                leftIds[i],
                if (stale) context.getString(R.string.cp_new_period) else b.optString("left"),
            )

            v.setViewVisibility(chipNearIds[i], if (state == "near") View.VISIBLE else View.GONE)
            v.setViewVisibility(chipOverIds[i], if (state == "over") View.VISIBLE else View.GONE)

            v.setViewVisibility(barOkIds[i], if (state == "ok") View.VISIBLE else View.GONE)
            v.setViewVisibility(barNearIds[i], if (state == "near") View.VISIBLE else View.GONE)
            v.setViewVisibility(barOverIds[i], if (state == "over") View.VISIBLE else View.GONE)
            v.setProgressBar(barOkIds[i], 100, pct, false)
            v.setProgressBar(barNearIds[i], 100, pct, false)
            v.setProgressBar(barOverIds[i], 100, pct, false)
        }

        // Text grows with the space the widget has (1.0 at the designed size).
        // Rows already stretch to share the height (layout_weight); the 10dp bars
        // stay as designed because ProgressBar clamps to its XML min/max height.
        val s = WidgetSizing.budgetsScale(widthDp.toFloat(), heightDp.toFloat(), shown)
        WidgetScaling.text(v, R.id.cp_bd_title, 12f, s)
        WidgetScaling.text(v, R.id.cp_bd_count, 12f, s)
        for (i in 0 until shown) {
            WidgetScaling.text(v, nameIds[i], 15f, s)
            WidgetScaling.text(v, pctIds[i], 13f, s)
            WidgetScaling.text(v, leftIds[i], 12f, s)
            WidgetScaling.text(v, chipNearIds[i], 11f, s)
            WidgetScaling.text(v, chipOverIds[i], 11f, s)
        }

        mgr.updateAppWidget(id, v)
    }
}
