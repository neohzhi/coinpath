package com.coinpath.app.widget

import android.app.PendingIntent
import android.content.Context
import android.content.SharedPreferences
import android.content.res.Configuration
import android.appwidget.AppWidgetManager
import android.os.Build
import android.os.Bundle
import android.os.LocaleList
import android.util.SizeF
import android.net.Uri
import com.coinpath.app.MainActivity
import com.coinpath.app.R
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import org.json.JSONObject
import java.util.Calendar
import java.util.GregorianCalendar
import java.util.Locale

/**
 * Reads the snapshot written by Dart (lib/features/home_widget/domain/widget_snapshot.dart)
 * and holds the small amount of logic the widgets need to stay honest while
 * they are older than the data behind them:
 *
 *  - "today" and "this month" are recomputed here, from stored absolute dates;
 *  - a row whose period has ended is shown as stale instead of wrong.
 *
 * All colours come from XML resources (never from code) so a system dark-mode
 * change re-skins widgets that are already on the home screen.
 */
internal object WidgetData {
    /** Must equal PluginHomeWidgetGateway.snapshotKey in Dart. */
    private const val KEY = "coinpath_widget_snapshot_v1"
    private const val SCHEMA = 1

    const val LINK_HOME = "coinpath://widget/tab?i=0"
    const val LINK_BUDGETS = "coinpath://widget/tab?i=2"
    const val LINK_ADD_EXPENSE = "coinpath://widget/add?type=expense"
    const val LINK_ADD_INCOME = "coinpath://widget/add?type=income"
    const val LINK_ADD_TRANSFER = "coinpath://widget/add?type=transfer"
    const val LINK_TEMPLATES = "coinpath://widget/templates"

    /** Bills further away than this are not shown (matches Dart's look-ahead). */
    const val BILL_LOOKAHEAD_DAYS = 7L

    /** Null when nothing has been written yet or the data is unreadable/newer. */
    fun read(prefs: SharedPreferences): JSONObject? = try {
        val raw = prefs.getString(KEY, null)
        val json = if (raw.isNullOrEmpty()) null else JSONObject(raw)
        if (json != null && json.optInt("v", 0) == SCHEMA) effective(json, todayEpochDay()) else null
    } catch (e: Exception) {
        null
    }

    /** The latest precomputed state that has started by [today]; see `future` in the Dart builder. */
    private fun effective(json: JSONObject, today: Long): JSONObject {
        val future = json.optJSONArray("future") ?: return json
        var current = json
        for (i in 0 until future.length()) {
            val entry = future.optJSONObject(i) ?: continue
            if (entry.optLong("from", Long.MAX_VALUE) <= today) current = entry.optJSONObject("snapshot") ?: current
        }
        return current
    }

    /**
     * The widget's real size in dp for the current orientation. Launchers report
     * the *smallest* height as MIN_HEIGHT (landscape) and the largest as MAX_HEIGHT
     * (portrait), so using MIN_HEIGHT on a phone held upright under-counts how much fits.
     */
    fun sizeDp(context: Context, o: Bundle): Pair<Int, Int> {
        val landscape = context.resources.configuration.orientation == Configuration.ORIENTATION_LANDSCAPE
        val minW = o.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 0)
        val maxW = o.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_WIDTH, 0)
        val minH = o.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT, 0)
        val maxH = o.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 0)
        val w = (if (landscape) maxW else minW).takeIf { it > 0 } ?: maxOf(minW, maxW).takeIf { it > 0 } ?: 250
        val h = (if (landscape) minH else maxH).takeIf { it > 0 } ?: maxOf(minH, maxH).takeIf { it > 0 } ?: 110
        return Pair(w, h)
    }

    /**
     * The sizes (dp) the launcher says this widget can currently have (portrait and landscape).
     * Android 12+ only; empty when the launcher does not report them.
     */
    @Suppress("DEPRECATION")
    fun reportedSizes(o: Bundle): List<Pair<Float, Float>> {
        if (android.os.Build.VERSION.SDK_INT < android.os.Build.VERSION_CODES.S) return emptyList()
        val list = o.getParcelableArrayList<SizeF>(AppWidgetManager.OPTION_APPWIDGET_SIZES) ?: return emptyList()
        return list.map { it.width to it.height }
    }

    /**
     * Height in dp that is actually available to content: [heightDp] (the size the
     * launcher picked on Android 12+, or reported on older versions) divided by the
     * user's font scale, so large system fonts (which make every line taller) trigger
     * the compact layouts earlier instead of clipping.
     */
    fun contentHeightDp(context: Context, heightDp: Int): Int {
        val scale = maxOf(1f, context.resources.configuration.fontScale)
        return (heightDp / scale).toInt()
    }

    /** Days since 1970-01-01 of today's local calendar date (same rule as Dart). */
    fun todayEpochDay(): Long {
        val cal = Calendar.getInstance()
        val local = cal.timeInMillis +
            cal.get(Calendar.ZONE_OFFSET) + cal.get(Calendar.DST_OFFSET)
        return Math.floorDiv(local, 86_400_000L)
    }

    /** "2026-11": compared with the snapshot's month key. */
    fun currentMonthKey(): String {
        val cal = GregorianCalendar()
        return String.format(
            java.util.Locale.US, "%04d-%02d",
            cal.get(Calendar.YEAR), cal.get(Calendar.MONTH) + 1,
        )
    }

    /**
     * Returns a [Context] configured with the snapshot's BCP-47 `"locale"` tag
     * so widgets follow the in-app language choice. Falls back to [context]
     * (phone language) before the first snapshot exists.
     */
    fun localizedContext(context: Context, snap: JSONObject?): Context {
        val tag = snap?.optString("locale").orEmpty().trim()
        if (tag.isEmpty()) return context
        val locale = Locale.forLanguageTag(tag)
        if (locale.language.isEmpty()) return context
        val config = Configuration(context.resources.configuration)
        config.setLocale(locale)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            config.setLocales(LocaleList(locale))
        }
        return context.createConfigurationContext(config)
    }

    fun daysLabel(context: Context, days: Long): String = when (days) {
        0L -> context.getString(R.string.cp_today)
        1L -> context.getString(R.string.cp_tomorrow)
        else -> context.resources.getQuantityString(R.plurals.cp_in_days, days.toInt(), days.toInt())
    }

    /** A tap target that opens the app with a widget link (see WidgetAction in Dart). */
    fun link(context: Context, uri: String): PendingIntent =
        HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java, Uri.parse(uri))
}
