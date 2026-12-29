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
 * Budgets, most-used first. The arrangement follows the size (see WidgetSizing.budgetsKind):
 *  - LIST:  as many rows as the height holds (the app writes up to WidgetSnapshotBuilder.maxBudgets),
 *           spare height shared as padding with the group centred;
 *  - STRIP: 4 x 1, the most-used budget as a single row;
 *  - TINY:  2 x 1, the same without the amount left;
 *  - HERO:  2 x 2, the most-used budget as a card (name, big percentage, bar, amount left).
 */
class BudgetsWidgetProvider : HomeWidgetProvider() {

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
        val sizes = WidgetSizing.withExactSizes(WidgetSizing.BUDGETS_SIZES, WidgetData.reportedSizes(options))
        val views = ResponsiveViews.sized(sizes) { w, h ->
            build(context, snap, w, h)
        } ?: run {
            // Android 11 and older: one layout for the size the launcher reports.
            val (w, h) = WidgetData.sizeDp(context, options)
            build(context, snap, w, h)
        }
        mgr.updateAppWidget(id, views)
    }

    /** What one budget row shows, resolved once so every arrangement agrees. */
    private class Item(val name: String, val left: String, val state: String, val pct: Int, val stale: Boolean)

    private fun item(context: Context, b: JSONObject, today: Long): Item {
        // The budget's period ended after the app last wrote: don't show last
        // period's numbers as if they were current.
        val stale = b.optLong("endEpochDay", Long.MAX_VALUE) <= today
        return Item(
            name = b.optString("name"),
            left = if (stale) context.getString(R.string.cp_new_period) else b.optString("left"),
            state = if (stale) "ok" else b.optString("state", "ok"),
            pct = if (stale) 0 else b.optInt("pct", 0).coerceIn(0, 100),
            stale = stale,
        )
    }

    private fun pctText(entry: Item) = if (entry.stale) "" else "${entry.pct}%"

    private fun rowText(context: Context, entry: Item) = WidgetSizing.BudgetText(
        name = entry.name,
        chip = when (entry.state) {
            "near" -> context.getString(R.string.cp_budget_near)
            "over" -> context.getString(R.string.cp_budget_over)
            else -> ""
        },
        left = entry.left,
        pct = pctText(entry),
    )

    private fun build(context: Context, snap: JSONObject?, widthDp: Int, rawHeightDp: Int): RemoteViews {
        val locCtx = WidgetData.localizedContext(context, snap)
        val heightDp = WidgetData.contentHeightDp(context, rawHeightDp)
        val kind = WidgetSizing.budgetsKind(widthDp.toFloat(), heightDp.toFloat())
        val count = snap?.optInt("budgetCount", 0) ?: 0
        // A malformed entry is skipped rather than crashing the widget.
        val raw = snap?.optJSONArray("budgets")
        val budgets = (0 until (raw?.length() ?: 0)).mapNotNull { raw?.optJSONObject(it) }
        val hasBudgets = count > 0 && budgets.isNotEmpty()

        if (kind == WidgetSizing.BudgetsKind.HERO && hasBudgets) {
            return buildHero(context, locCtx, budgets[0], count, widthDp, heightDp)
        }

        // Colours come from res/values and res/values-night: the widget follows the
        // PHONE's light/dark setting, not the app's own theme.
        val v = RemoteViews(context.packageName, R.layout.cp_widget_budgets)
        v.setOnClickPendingIntent(R.id.cp_bd_root, WidgetData.link(context, WidgetData.LINK_BUDGETS))
        v.setTextViewText(R.id.cp_bd_title, locCtx.getString(R.string.cp_budgets))

        // The launcher may re-apply this update onto the view it already shows, so
        // always clear the rows first; otherwise they would pile up.
        v.removeAllViews(R.id.cp_bd_rows)
        v.setViewVisibility(R.id.cp_bd_rows, View.VISIBLE)
        v.setViewVisibility(R.id.cp_bd_empty, View.GONE)
        v.setTextViewText(R.id.cp_bd_count, "")

        // A one-row widget has no room for the "Budgets" header; the row is the content.
        val glance = kind == WidgetSizing.BudgetsKind.STRIP || kind == WidgetSizing.BudgetsKind.TINY
        v.setViewVisibility(R.id.cp_bd_header, if (glance) View.GONE else View.VISIBLE)

        if (!hasBudgets) {
            if (!glance) WidgetScaling.padding(context, v, R.id.cp_bd_root, 16f, 14f, 12f)
            v.setTextViewText(
                R.id.cp_bd_empty,
                locCtx.getString(if (snap == null) R.string.cp_open_to_load else R.string.cp_no_budgets),
            )
            showEmptyMessage(v)
            return v
        }
        v.setTextViewText(
            R.id.cp_bd_count,
            locCtx.resources.getQuantityString(R.plurals.cp_budgets_count, count, count),
        )

        val today = WidgetData.todayEpochDay()
        val entries = budgets.map { item(locCtx, it, today) }
        val texts = entries.map { rowText(locCtx, it) }
        val fontScale = context.resources.configuration.fontScale

        val plan: WidgetSizing.BudgetsPlan
        val showLeft: Boolean
        if (glance) {
            val g = WidgetSizing.budgetsGlance(widthDp.toFloat(), heightDp.toFloat())
            plan = WidgetSizing.BudgetsPlan(1, g.scale, 0f)
            showLeft = WidgetSizing.budgetsShowLeft(widthDp.toFloat()) &&
                WidgetSizing.budgetFitsInline(widthDp.toFloat(), g.scale, fontScale, texts[0], true)
            WidgetScaling.padding(context, v, R.id.cp_bd_root, 14f, g.padDp, g.padDp)
        } else {
            val list = WidgetSizing.budgetsList(widthDp.toFloat(), heightDp.toFloat(), fontScale, texts)
            plan = list.plan
            showLeft = list.showLeft
            // The launcher may reuse a view padded for the one-row layout: restore the XML padding.
            WidgetScaling.padding(context, v, R.id.cp_bd_root, 16f, 14f, 12f)
        }
        val s = plan.scale
        val rowLayout =
            if (plan.stacked) R.layout.cp_widget_budget_row_stacked else R.layout.cp_widget_budget_row

        val nearLabel = locCtx.getString(R.string.cp_budget_near)
        val overLabel = locCtx.getString(R.string.cp_budget_over)
        for (entry in entries.take(plan.rows)) {
            val row = RemoteViews(context.packageName, rowLayout)
            row.setTextViewText(R.id.cp_bd_name, entry.name)
            row.setTextViewText(R.id.cp_bd_pct, pctText(entry))
            row.setTextViewText(R.id.cp_bd_left, entry.left)
            row.setTextViewText(R.id.cp_bd_chip_near, nearLabel)
            row.setTextViewText(R.id.cp_bd_chip_over, overLabel)
            row.setViewVisibility(R.id.cp_bd_left, if (showLeft) View.VISIBLE else View.GONE)
            row.setViewVisibility(R.id.cp_bd_chip_near, if (entry.state == "near") View.VISIBLE else View.GONE)
            row.setViewVisibility(R.id.cp_bd_chip_over, if (entry.state == "over") View.VISIBLE else View.GONE)
            row.setViewVisibility(R.id.cp_bd_bar_ok, if (entry.state == "ok") View.VISIBLE else View.GONE)
            row.setViewVisibility(R.id.cp_bd_bar_near, if (entry.state == "near") View.VISIBLE else View.GONE)
            row.setViewVisibility(R.id.cp_bd_bar_over, if (entry.state == "over") View.VISIBLE else View.GONE)
            row.setProgressBar(R.id.cp_bd_bar_ok, 100, entry.pct, false)
            row.setProgressBar(R.id.cp_bd_bar_near, 100, entry.pct, false)
            row.setProgressBar(R.id.cp_bd_bar_over, 100, entry.pct, false)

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

    /** 2 x 2: the most-used budget as a card, with a hint that there are more. */
    private fun buildHero(
        context: Context,
        locCtx: Context,
        budget: JSONObject,
        count: Int,
        widthDp: Int,
        heightDp: Int,
    ): RemoteViews {
        val v = RemoteViews(context.packageName, R.layout.cp_widget_budgets_hero)
        v.setOnClickPendingIntent(R.id.cp_bh_root, WidgetData.link(context, WidgetData.LINK_BUDGETS))

        val entry = item(locCtx, budget, WidgetData.todayEpochDay())
        v.setTextViewText(R.id.cp_bh_name, entry.name)
        v.setTextViewText(R.id.cp_bh_pct, if (entry.stale) "—" else "${entry.pct}%")
        v.setTextViewText(R.id.cp_bh_left, entry.left)
        v.setTextViewText(R.id.cp_bh_chip_near, locCtx.getString(R.string.cp_budget_near))
        v.setTextViewText(R.id.cp_bh_chip_over, locCtx.getString(R.string.cp_budget_over))
        v.setViewVisibility(R.id.cp_bh_chip_near, if (entry.state == "near") View.VISIBLE else View.GONE)
        v.setViewVisibility(R.id.cp_bh_chip_over, if (entry.state == "over") View.VISIBLE else View.GONE)
        v.setViewVisibility(R.id.cp_bh_bar_ok, if (entry.state == "ok") View.VISIBLE else View.GONE)
        v.setViewVisibility(R.id.cp_bh_bar_near, if (entry.state == "near") View.VISIBLE else View.GONE)
        v.setViewVisibility(R.id.cp_bh_bar_over, if (entry.state == "over") View.VISIBLE else View.GONE)
        v.setProgressBar(R.id.cp_bh_bar_ok, 100, entry.pct, false)
        v.setProgressBar(R.id.cp_bh_bar_near, 100, entry.pct, false)
        v.setProgressBar(R.id.cp_bh_bar_over, 100, entry.pct, false)
        val s = WidgetSizing.budgetsHeroScale(widthDp.toFloat(), heightDp.toFloat())
        // The amount left is never cut to make room for the "+N more" hint.
        val more = if (count > 1) locCtx.getString(R.string.cp_n_more, count - 1) else ""
        val sp = s * context.resources.configuration.fontScale
        val footer = WidgetSizing.textWidth(entry.left, 12f * sp) + 6f + WidgetSizing.textWidth(more, 11f * sp)
        if (more.isNotEmpty() && footer <= widthDp - 28f) {
            v.setTextViewText(R.id.cp_bh_more, more)
            v.setViewVisibility(R.id.cp_bh_more, View.VISIBLE)
        } else {
            v.setViewVisibility(R.id.cp_bh_more, View.GONE)
        }

        WidgetScaling.text(v, R.id.cp_bh_name, 15f, s)
        WidgetScaling.text(v, R.id.cp_bh_pct, 34f, s)
        WidgetScaling.text(v, R.id.cp_bh_left, 12f, s)
        WidgetScaling.text(v, R.id.cp_bh_more, 11f, s)
        WidgetScaling.text(v, R.id.cp_bh_chip_near, 11f, s)
        WidgetScaling.text(v, R.id.cp_bh_chip_over, 11f, s)
        for (bar in intArrayOf(R.id.cp_bh_bar_ok, R.id.cp_bh_bar_near, R.id.cp_bh_bar_over)) {
            WidgetScaling.box(v, bar, heightDp = 10f * s)
        }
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
