package com.coinpath.app.widget

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.os.Bundle
import android.widget.RemoteViews
import org.json.JSONObject
import com.coinpath.app.R
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * Resizable. A short widget shows the four round buttons in a row (icons only
 * when tight, with labels when there is room); a tall one rearranges them into
 * a 2 x 2 grid. Expense / Income / Transfer
 * open the add form with the type chosen; the fourth button logs the user's
 * first usable template (the app shows Undo) or opens the templates screen.
 */
class QuickAddWidgetProvider : HomeWidgetProvider() {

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
        val views = ResponsiveViews.sized(WidgetSizing.QUICK_ADD_WIDTHS, WidgetSizing.QUICK_ADD_HEIGHTS) { w, h ->
            build(context, snap, w, h)
        } ?: run {
            // Android 11 and older: one layout for the size the launcher reports.
            val (w, h) = WidgetData.sizeDp(context, mgr.getAppWidgetOptions(id))
            build(context, snap, w, h)
        }
        mgr.updateAppWidget(id, views)
    }

    private fun build(context: Context, snap: JSONObject?, widthDp: Int, heightDp: Int): RemoteViews {
        val template = snap?.optJSONObject("template")
        // Android 12+: the four buttons are sized from the widget's real width AND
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
            contentHeight < 96 -> WidgetSizing.QuickAddMode.ROW_COMPACT
            else -> WidgetSizing.QuickAddMode.ROW_LABELLED
        }

        val layout = layoutFor(mode)
        val v = RemoteViews(context.packageName, layout)

        v.setOnClickPendingIntent(R.id.cp_btn_expense, WidgetData.link(context, WidgetData.LINK_ADD_EXPENSE))
        v.setOnClickPendingIntent(R.id.cp_btn_income, WidgetData.link(context, WidgetData.LINK_ADD_INCOME))
        v.setOnClickPendingIntent(R.id.cp_btn_transfer, WidgetData.link(context, WidgetData.LINK_ADD_TRANSFER))

        if (template != null && template.optString("id").isNotEmpty()) {
            v.setTextViewText(R.id.cp_lbl_template, template.optString("name"))
            val uri = "coinpath://widget/template?id=" + Uri.encode(template.optString("id"))
            v.setOnClickPendingIntent(R.id.cp_btn_template, WidgetData.link(context, uri))
        } else {
            v.setTextViewText(R.id.cp_lbl_template, context.getString(R.string.cp_templates))
            v.setOnClickPendingIntent(R.id.cp_btn_template, WidgetData.link(context, WidgetData.LINK_TEMPLATES))
        }

        if (plan != null) {
            val circles = intArrayOf(
                R.id.cp_qa_circle_expense, R.id.cp_qa_circle_income,
                R.id.cp_qa_circle_transfer, R.id.cp_qa_circle_template,
            )
            val icons = intArrayOf(
                R.id.cp_qa_icon_expense, R.id.cp_qa_icon_income,
                R.id.cp_qa_icon_transfer, R.id.cp_qa_icon_template,
            )
            for (i in circles.indices) {
                WidgetScaling.box(v, circles[i], plan.circleDp, plan.circleDp)
                WidgetScaling.box(v, icons[i], plan.iconDp, plan.iconDp)
            }
            if (plan.labels) {
                for (label in intArrayOf(R.id.cp_lbl_expense, R.id.cp_lbl_income, R.id.cp_lbl_transfer, R.id.cp_lbl_template)) {
                    WidgetScaling.text(v, label, plan.labelSp, 1f)
                }
            }
        }

        return v
    }

    // Colours come from res/values and res/values-night: the widget follows the
    // PHONE's light/dark setting, not the app's own theme.
    private fun layoutFor(mode: WidgetSizing.QuickAddMode): Int = when (mode) {
        WidgetSizing.QuickAddMode.GRID -> R.layout.cp_widget_quick_add_grid
        WidgetSizing.QuickAddMode.ROW_COMPACT -> R.layout.cp_widget_quick_add_compact
        WidgetSizing.QuickAddMode.ROW_LABELLED -> R.layout.cp_widget_quick_add
    }
}
