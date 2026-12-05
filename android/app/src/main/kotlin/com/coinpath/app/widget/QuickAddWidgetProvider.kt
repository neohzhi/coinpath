package com.coinpath.app.widget

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.os.Bundle
import android.widget.RemoteViews
import com.coinpath.app.R
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * Resizable. Under ~96dp tall (a one-row Pixel widget) it shows only the four
 * round icon buttons; taller (a one-row Samsung widget is ~107dp) the same
 * buttons with labels. Expense / Income / Transfer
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
        val template = snap?.optJSONObject("template")
        val options = mgr.getAppWidgetOptions(id)
        val resizable = WidgetScaling.canResizeViews
        // Android 12+: the buttons are sized from the widget's real width AND height
        // (see WidgetSizing.quickAdd), and labels stay while the circles remain a
        // comfortable tap target. Older versions cannot resize elements, so they keep
        // the fixed 54/56dp buttons and the original rule: labels from about 95dp up.
        val plan = if (resizable) {
            val (widthDp, heightDp) = WidgetData.sizeDp(context, options)
            WidgetSizing.quickAdd(widthDp.toFloat(), heightDp.toFloat(), context.resources.configuration.fontScale)
        } else {
            null
        }
        val compact = if (plan != null) !plan.labels else WidgetData.contentHeightDp(context, options) < 96

        val layout = when (WidgetData.theme(snap)) {
            "light" -> if (compact) R.layout.cp_widget_quick_add_compact_light else R.layout.cp_widget_quick_add_light
            "dark" -> if (compact) R.layout.cp_widget_quick_add_compact_dark else R.layout.cp_widget_quick_add_dark
            else -> if (compact) R.layout.cp_widget_quick_add_compact else R.layout.cp_widget_quick_add
        }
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

        mgr.updateAppWidget(id, v)
    }
}
