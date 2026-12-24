package com.coinpath.app.widget

import android.content.Context
import android.os.Build
import android.util.SizeF
import android.util.TypedValue
import android.widget.RemoteViews

/**
 * Thin RemoteViews helpers that apply a scale from [WidgetSizing].
 *
 * What works where:
 *  - text size and padding: every Android version (setTextViewTextSize /
 *    setViewPadding);
 *  - element width/height (circles, icons, the balance box, the button):
 *    Android 12 (API 31) and newer only (setViewLayoutWidth/Height). On older
 *    versions those elements keep the dp sizes from the XML, so the widget looks
 *    exactly as it did before this change, never worse.
 */
internal object WidgetScaling {

    /** True when RemoteViews can resize elements at runtime. */
    val canResizeViews: Boolean
        get() = Build.VERSION.SDK_INT >= Build.VERSION_CODES.S

    /** [baseSp] x [scale], floored at 10sp so small text stays legible. */
    fun text(v: RemoteViews, id: Int, baseSp: Float, scale: Float) {
        v.setTextViewTextSize(id, TypedValue.COMPLEX_UNIT_SP, maxOf(10f, baseSp * scale))
    }

    /** Resizes a view to [widthDp] x [heightDp]; a null side is left alone. No-op below API 31. */
    fun box(v: RemoteViews, id: Int, widthDp: Float? = null, heightDp: Float? = null) {
        // Checked inline (not via canResizeViews) so Android lint sees the API 31 guard.
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return
        if (widthDp != null) v.setViewLayoutWidth(id, widthDp, TypedValue.COMPLEX_UNIT_DIP)
        if (heightDp != null) v.setViewLayoutHeight(id, heightDp, TypedValue.COMPLEX_UNIT_DIP)
    }

    /** Symmetric-sides padding in dp (left/right absolute, so use it only where both are equal). */
    fun padding(
        context: Context,
        v: RemoteViews,
        id: Int,
        horizontalDp: Float,
        topDp: Float,
        bottomDp: Float,
    ) {
        val d = context.resources.displayMetrics.density
        fun px(dp: Float) = (dp * d + 0.5f).toInt()
        v.setViewPadding(id, px(horizontalDp), px(topDp), px(horizontalDp), px(bottomDp))
    }
}

/**
 * Android 12+ responsive widgets: hands the launcher one finished RemoteViews per
 * size and lets IT choose the best fit for the widget's real size. That works
 * even when the provider is not told about a resize, and when the options the
 * launcher reports are rounded or stale. Returns null below Android 12; callers
 * then build a single RemoteViews from the reported size as before.
 */
internal object ResponsiveViews {
    fun sized(
        sizesDp: List<Pair<Float, Float>>,
        make: (widthDp: Int, heightDp: Int) -> RemoteViews,
    ): RemoteViews? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return null
        val map = LinkedHashMap<SizeF, RemoteViews>()
        for ((w, h) in sizesDp) {
            map[SizeF(w, h)] = make(w.toInt(), h.toInt())
        }
        return RemoteViews(map)
    }
}
