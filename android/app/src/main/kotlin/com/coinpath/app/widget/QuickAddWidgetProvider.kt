package com.coinpath.app.widget

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews
import com.coinpath.app.R
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * Resizable. A 2 x 1 widget keeps only Expense and Income. A wider short widget shows the four round
 * buttons in a row; a taller one rearranges them into a 2 x 2 grid. Expense / Income / Transfer open the
 * add form with the type chosen; the fourth button opens the app's template picker (or the templates
 * screen when there are none).
 *
 * The SIZE of the buttons is not computed here. Each button is one picture that its layout stretches to
 * fill its cell (after the label has taken its height, so the label is never cut off), up to 72dp. That
 * makes every widget size, on every phone and launcher, scale the same way. Once a cell is taller than a
 * full-size button plus its label, a "tall" layout keeps the button at 72dp and centres button and label
 * in the cell. All this class decides is the arrangement, whether the labels fit and whether the cell is
 * that tall (see [WidgetSizing.quickAdd]).
 */
class QuickAddWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        appWidgetIds.forEach { render(context, appWidgetManager, it, appWidgetManager.getAppWidgetOptions(it)) }
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle,
    ) {
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
        // Use the options this callback delivers: re-reading them from the manager right after a resize can still
        // return the previous size.
        render(context, appWidgetManager, appWidgetId, newOptions)
    }

    private fun render(context: Context, mgr: AppWidgetManager, id: Int, options: Bundle) {
        // The launcher's own list of sizes for this widget joins the fixed list, so the arrangement is chosen
        // for the widget's real shape on any phone and launcher grid.
        val sizes = WidgetSizing.withExactSizes(WidgetSizing.QUICK_ADD_SIZES, WidgetData.reportedSizes(options))
        val views = ResponsiveViews.sized(sizes) { w, h ->
            build(context, w, h)
        } ?: run {
            // Android 11 and older: one layout for the size the launcher reports.
            val (w, h) = WidgetData.sizeDp(context, options)
            build(context, w, h)
        }
        mgr.updateAppWidget(id, views)
    }

    private fun build(context: Context, widthDp: Int, heightDp: Int): RemoteViews {
        val plan = WidgetSizing.quickAdd(widthDp.toFloat(), heightDp.toFloat(), context.resources.configuration.fontScale)
        // A 2 x 1 has no Transfer or Templates button: their views are not in its layout.
        val pair = plan.mode == WidgetSizing.QuickAddMode.PAIR
        val v = RemoteViews(context.packageName, layoutFor(plan))

        v.setOnClickPendingIntent(R.id.cp_btn_expense, WidgetData.link(context, WidgetData.LINK_ADD_EXPENSE))
        v.setOnClickPendingIntent(R.id.cp_btn_income, WidgetData.link(context, WidgetData.LINK_ADD_INCOME))
        if (!pair) {
            v.setOnClickPendingIntent(R.id.cp_btn_transfer, WidgetData.link(context, WidgetData.LINK_ADD_TRANSFER))

            // The fourth button always opens the template picker in the app, so the user chooses which
            // template to add. Its label stays fixed ("Templates"); it must not turn into a template's name.
            v.setTextViewText(R.id.cp_lbl_template, context.getString(R.string.cp_templates))
            v.setOnClickPendingIntent(R.id.cp_btn_template, WidgetData.link(context, WidgetData.LINK_TEMPLATES))
        }

        // Labels are shown whenever the text fits next to a usable button; the layout gives the label its
        // height first and the button takes the rest.
        val labelIds = if (pair) {
            intArrayOf(R.id.cp_lbl_expense, R.id.cp_lbl_income)
        } else {
            intArrayOf(R.id.cp_lbl_expense, R.id.cp_lbl_income, R.id.cp_lbl_transfer, R.id.cp_lbl_template)
        }
        for (label in labelIds) {
            v.setViewVisibility(label, if (plan.labels) View.VISIBLE else View.GONE)
            if (plan.labels) WidgetScaling.text(v, label, plan.labelSp, 1f)
        }
        return v
    }

    // Colours come from res/values and res/values-night: the widget follows the
    // PHONE's light/dark setting, not the app's own theme.
    private fun layoutFor(plan: WidgetSizing.QuickAddPlan): Int = when (plan.mode) {
        WidgetSizing.QuickAddMode.PAIR -> if (plan.roomy) R.layout.cp_widget_quick_add_pair_tall else R.layout.cp_widget_quick_add_pair
        WidgetSizing.QuickAddMode.GRID -> if (plan.roomy) R.layout.cp_widget_quick_add_grid_tall else R.layout.cp_widget_quick_add_grid
        WidgetSizing.QuickAddMode.ROW_COMPACT -> R.layout.cp_widget_quick_add_compact
        WidgetSizing.QuickAddMode.ROW_LABELLED -> if (plan.roomy) R.layout.cp_widget_quick_add_tall else R.layout.cp_widget_quick_add
    }
}
