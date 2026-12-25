package com.coinpath.app.capture

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject
import java.util.UUID

/**
 * On-device state for notification capture. Holds parsed fields only, never notification text.
 * Excluded from backups (see res/xml). Called from the main thread only.
 */
internal class CaptureStore(context: Context) {
    private val prefs = context.getSharedPreferences("coinpath_capture", Context.MODE_PRIVATE)

    /** True only after the user agreed to the in-app disclosure. */
    var enabled: Boolean
        get() = prefs.getBoolean("enabled", false)
        set(value) {
            if (value) prefs.edit().putBoolean("enabled", true).apply() else prefs.edit().clear().apply()
        }

    fun apps(): List<Map<String, Any>> = read("apps").map {
        mapOf(
            "id" to it.getString("id"),
            "name" to it.getString("name"),
            "allowed" to (appState(it) == AppState.ALLOWED),
        )
    }

    /** Records a parsed payment, as far as [CapturePolicy] lets this app's payments be kept. */
    fun recordPayment(appId: String, appName: String, expense: ParsedExpense, time: Long) {
        val apps = read("apps")
        val known = apps.firstOrNull { it.getString("id") == appId }
        if (known == null && apps.size >= MAX_APPS) return
        val app = known ?: JSONObject()
            .put("id", appId)
            .put("name", appName)
            .put("state", AppState.PENDING.key)

        val action = CapturePolicy.actionFor(appState(app), app.optBoolean("previewed"))
        if (action == CaptureAction.PREVIEW) app.put("previewed", true)
        if (known == null) {
            write("apps", apps + app)
        } else if (action == CaptureAction.PREVIEW) {
            write("apps", apps)
        }
        if (action != CaptureAction.DROP) {
            add(appId, appName, expense, time, needsAppApproval = action == CaptureAction.PREVIEW)
        }
    }

    fun setAllowed(id: String, allowed: Boolean) {
        val state = if (allowed) AppState.ALLOWED else AppState.IGNORED
        write(
            "apps",
            read("apps").onEach {
                if (it.getString("id") == id) it.put("allowed", allowed).put("state", state.key)
            },
        )
        val pending = read("pending")
        write(
            "pending",
            if (allowed) {
                pending.onEach { if (it.optString("appId") == id) it.put("needsAppApproval", false) }
            } else {
                pending.filter { it.optString("appId") != id }
            },
        )
    }

    fun pending(now: Long = System.currentTimeMillis()): List<Map<String, Any?>> {
        val kept = live("pending", now - KEEP_MS)
        // Expired items are deleted, not just hidden.
        if (kept.size < read("pending").size) write("pending", kept)
        return kept.map {
            mapOf(
                "id" to it.getString("id"),
                "appId" to it.optString("appId"),
                "app" to it.getString("app"),
                "amountMinor" to it.getLong("amountMinor"),
                "currency" to it.getString("currency"),
                "merchant" to it.optString("merchant").ifEmpty { null },
                "time" to it.getLong("time"),
                "needsAppApproval" to it.optBoolean("needsAppApproval", false),
            )
        }
    }

    private fun add(
        appId: String,
        appName: String,
        expense: ParsedExpense,
        time: Long,
        needsAppApproval: Boolean,
    ) {
        // Apps often re-post or update a notification. `seen` outlives dismissal, so it keeps only a hash.
        val key = "$appId|${expense.amountMinor}|${expense.currency}|${expense.merchant.orEmpty()}".hashCode()
        val seen = live("seen", time - SEEN_MS)
        if (seen.any { it.getInt("key") == key && kotlin.math.abs(time - it.getLong("time")) < REPOST_MS }) return
        write("seen", (seen + JSONObject().put("key", key).put("time", time)).takeLast(MAX_ITEMS))

        val item = JSONObject()
            .put("id", UUID.randomUUID().toString())
            .put("appId", appId)
            .put("app", appName)
            .put("amountMinor", expense.amountMinor)
            .put("currency", expense.currency)
            .put("merchant", expense.merchant.orEmpty())
            .put("time", time)
            .put("needsAppApproval", needsAppApproval)
        write("pending", (live("pending", time - KEEP_MS) + item).takeLast(MAX_ITEMS))
    }

    fun remove(ids: Collection<String>) = write("pending", read("pending").filter { it.getString("id") !in ids })

    fun clearPending() {
        write("pending", emptyList())
        // The previews are gone unreviewed, so undecided apps may offer one again.
        write("apps", read("apps").onEach { if (appState(it) == AppState.PENDING) it.put("previewed", false) })
    }

    private fun appState(app: JSONObject) = CapturePolicy.stateOf(
        app.optString("state"),
        if (app.has("allowed")) app.optBoolean("allowed") else null,
    )

    private fun live(key: String, oldest: Long) = read(key).filter { it.getLong("time") >= oldest }

    private fun read(key: String): List<JSONObject> = try {
        val array = JSONArray(prefs.getString(key, "[]"))
        List(array.length()) { array.getJSONObject(it) }
    } catch (e: org.json.JSONException) {
        emptyList()
    }

    private fun write(key: String, items: List<JSONObject>) {
        prefs.edit().putString(key, JSONArray(items).toString()).apply()
    }

    private companion object {
        const val MAX_APPS = 60
        const val MAX_ITEMS = 100
        const val KEEP_MS = 30L * 24 * 60 * 60 * 1000
        const val REPOST_MS = 2L * 60 * 1000
        const val SEEN_MS = 24L * 60 * 60 * 1000
    }
}
