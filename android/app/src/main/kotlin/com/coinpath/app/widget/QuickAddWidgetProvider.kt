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
        val heightDp = WidgetData.contentHeightDp(context, mgr.getAppWidgetOptions(id))
        // Labels (and the template's name) are what make the icons unambiguous, so
        // keep them whenever they fit (about 95dp); icons only below that.
        val compact = heightDp < 96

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

        mgr.updateAppWidget(id, v)
    }
}
