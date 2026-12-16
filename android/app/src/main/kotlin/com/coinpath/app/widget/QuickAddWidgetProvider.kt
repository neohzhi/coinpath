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
 * Resizable. A 2 x 1 widget keeps only Expense and Income. A wider short widget
 * shows the four round buttons in a row (icons only when tight, with labels when
 * there is room); a tall one rearranges them into a 2 x 2 grid. Expense / Income / Transfer
 * open the add form with the type chosen; the fourth button opens the app's
 * template picker (or the templates screen when there are none).
 */
class QuickAddWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        appWidgetIds.forEach { render(context, appWidgetManager, it, widgetData, appWidgetManager.getAppWidgetOptions(it)) }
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
        // The launcher's own list of sizes for this widget joins the fixed list, so the
        // layout is chosen for the widget's real size on any phone and launcher grid.
        val sizes = WidgetSizing.withExactSizes(WidgetSizing.QUICK_ADD_SIZES, WidgetData.reportedSizes(options))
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
        // Android 12+: the buttons (two on a 2 x 1, otherwise four) are sized from the widget's real width AND
        // height, and the arrangement follows its shape: four across (icons only or
        // with labels) or a 2 x 2 grid once the widget is tall enough that a single
        // row would leave small buttons in a big card (see WidgetSizing.quickAdd).
        // Older versions cannot resize elements, so they keep the fixed 54/56dp
        // buttons, the original 96dp label rule, and use the grid only where two
        // rows of those buttons really fit.
        val plan = if (WidgetScaling.canResizeViews) {
            WidgetSizing.quickAdd(widthDp.toFloat(), heightDp.toFloat(), context.resources.configuration.fontScale)
        } else {
            null
        }
        val contentHeight = WidgetData.contentHeightDp(context, heightDp)
        val mode = plan?.mode ?: when {
            WidgetSizing.quickAddLegacyGrid(contentHeight.toFloat(), widthDp.toFloat()) -> WidgetSizing.QuickAddMode.GRID
            WidgetSizing.quickAddIsPair(widthDp.toFloat(), contentHeight.toFloat()) -> WidgetSizing.QuickAddMode.PAIR
            contentHeight < 96 -> WidgetSizing.QuickAddMode.ROW_COMPACT
            else -> WidgetSizing.QuickAddMode.ROW_LABELLED
        }
        // A 2 x 1 has no Transfer or Templates button: their views are not in its layout.
        val pair = mode == WidgetSizing.QuickAddMode.PAIR

        val layout = layoutFor(mode)
        val v = RemoteViews(context.packageName, layout)

        v.setOnClickPendingIntent(R.id.cp_btn_expense, WidgetData.link(context, WidgetData.LINK_ADD_EXPENSE))
        v.setOnClickPendingIntent(R.id.cp_btn_income, WidgetData.link(context, WidgetData.LINK_ADD_INCOME))

        if (pair) {
            // Labels only where there is room (the layout has them visible by default).
            val showLabels = plan?.labels ?: (contentHeight >= 96)
            val vis = if (showLabels) View.VISIBLE else View.GONE
            v.setViewVisibility(R.id.cp_lbl_expense, vis)
            v.setViewVisibility(R.id.cp_lbl_income, vis)
        } else {
            if (plan != null && mode == WidgetSizing.QuickAddMode.GRID && !plan.labels) {
                // A narrow 2 x 2: icons only.
                for (label in intArrayOf(R.id.cp_lbl_expense, R.id.cp_lbl_income, R.id.cp_lbl_transfer, R.id.cp_lbl_template)) {
                    v.setViewVisibility(label, View.GONE)
                }
            }
            v.setOnClickPendingIntent(R.id.cp_btn_transfer, WidgetData.link(context, WidgetData.LINK_ADD_TRANSFER))

            // The fourth button always opens the template picker in the app, so the
            // user chooses which template to add. Its label stays fixed ("Templates");
            // it must not turn into a template's name.
            v.setTextViewText(R.id.cp_lbl_template, context.getString(R.string.cp_templates))
            v.setOnClickPendingIntent(R.id.cp_btn_template, WidgetData.link(context, WidgetData.LINK_TEMPLATES))
        }

        if (plan != null) {
            val circles = if (pair) {
                intArrayOf(R.id.cp_qa_circle_expense, R.id.cp_qa_circle_income)
            } else {
                intArrayOf(
                    R.id.cp_qa_circle_expense, R.id.cp_qa_circle_income,
                    R.id.cp_qa_circle_transfer, R.id.cp_qa_circle_template,
                )
            }
            val icons = if (pair) {
                intArrayOf(R.id.cp_qa_icon_expense, R.id.cp_qa_icon_income)
            } else {
                intArrayOf(
                    R.id.cp_qa_icon_expense, R.id.cp_qa_icon_income,
                    R.id.cp_qa_icon_transfer, R.id.cp_qa_icon_template,
                )
            }
            for (i in circles.indices) {
                WidgetScaling.box(v, circles[i], plan.circleDp, plan.circleDp)
                WidgetScaling.box(v, icons[i], plan.iconDp, plan.iconDp)
            }
            if (plan.labels) {
                val labelIds = if (pair) {
                    intArrayOf(R.id.cp_lbl_expense, R.id.cp_lbl_income)
                } else {
                    intArrayOf(R.id.cp_lbl_expense, R.id.cp_lbl_income, R.id.cp_lbl_transfer, R.id.cp_lbl_template)
                }
                for (label in labelIds) {
                    WidgetScaling.text(v, label, plan.labelSp, 1f)
                }
            }
        }

        return v
    }

    // Colours come from res/values and res/values-night: the widget follows the
    // PHONE's light/dark setting, not the app's own theme.
    private fun layoutFor(mode: WidgetSizing.QuickAddMode): Int = when (mode) {
        WidgetSizing.QuickAddMode.PAIR -> R.layout.cp_widget_quick_add_pair
        WidgetSizing.QuickAddMode.GRID -> R.layout.cp_widget_quick_add_grid
        WidgetSizing.QuickAddMode.ROW_COMPACT -> R.layout.cp_widget_quick_add_compact
        WidgetSizing.QuickAddMode.ROW_LABELLED -> R.layout.cp_widget_quick_add
    }
}
