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
            if (value) {
                prefs.edit().putBoolean("enabled", true).apply()
                catchUpSince()
            } else {
                prefs.edit().clear().apply()
            }
        }

    /** Catch-up never reads anything posted before this: consent, or the last clear. */
    fun catchUpSince(): Long {
        if (!prefs.contains(SINCE)) restartCatchUp()
        return prefs.getLong(SINCE, 0)
    }

    private fun restartCatchUp() = prefs.edit().putLong(SINCE, System.currentTimeMillis()).apply()

    fun apps(): List<Map<String, Any>> = read("apps").map {
        mapOf(
            "id" to it.getString("id"),
            "name" to it.getString("name"),
            "allowed" to (appState(it) == AppState.ALLOWED),
        )
    }

    /** Records a parsed payment, as far as [CapturePolicy] lets this app's payments be kept. Returns true if state changed. */
    fun recordPayment(
        appId: String,
        appName: String,
        expense: ParsedExpense,
        time: Long,
        notificationKeyHash: Int? = null,
    ): Boolean {
        val apps = read("apps")
        val known = apps.firstOrNull { it.getString("id") == appId }
        if (known == null && apps.size >= MAX_APPS) return false
        val app = known ?: JSONObject()
            .put("id", appId)
            .put("name", appName)
            .put("state", AppState.PENDING.key)

        val action = CapturePolicy.actionFor(appState(app), app.optBoolean("previewed"))
        val queued = if (action != CaptureAction.DROP) {
            add(
                appId,
                appName,
                expense,
                time,
                needsAppApproval = action == CaptureAction.PREVIEW,
                notificationKeyHash = notificationKeyHash,
            )
        } else {
            false
        }
        if (action == CaptureAction.PREVIEW && queued) app.put("previewed", true)
        if (known == null) {
            write("apps", apps + app)
            return true
        } else if (action == CaptureAction.PREVIEW && queued) {
            write("apps", apps)
        }
        return queued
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
        notificationKeyHash: Int? = null,
    ): Boolean {
        // Apps often re-post or update a notification. `seen` outlives dismissal, so it keeps only hashes.
        val key = "$appId|${expense.amountMinor}|${expense.currency}|${expense.merchant.orEmpty()}".hashCode()
        val seen = live("seen", time - SEEN_MS)
        val duplicate = seen.any {
            if (it.getInt("key") != key) return@any false
            val sameNotif = notificationKeyHash != null &&
                it.has("notifKey") &&
                it.getInt("notifKey") == notificationKeyHash
            val sameTimestamp = it.getLong("time") == time
            val withinBurst = kotlin.math.abs(time - it.getLong("time")) < BURST_MS
            sameNotif || sameTimestamp || withinBurst
        }
        if (duplicate) return false
        val entry = JSONObject().put("key", key).put("time", time)
        if (notificationKeyHash != null) entry.put("notifKey", notificationKeyHash)
        write("seen", (seen + entry).takeLast(MAX_ITEMS))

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
        return true
    }

    /**
     * Removes [ids] and, when [appId] is given, switches that app on or off.
     * Returns a token holding the previous version of everything that changed.
     */
    fun resolve(ids: Collection<String>, appId: String?, allowed: Boolean): String {
        val pendingBefore = read("pending").map { it.toString() }
        val app = appId?.let { id -> read("apps").firstOrNull { it.getString("id") == id }?.toString() }
        if (appId != null) setAllowed(appId, allowed)
        write("pending", read("pending").filter { it.getString("id") !in ids })
        val pendingAfter = read("pending").map { it.toString() }.toSet()
        val token = JSONObject()
            .put("since", catchUpSince())
            .put("pending", JSONArray(pendingBefore.filter { it !in pendingAfter }.map { JSONObject(it) }))
        if (app != null) token.put("app", JSONObject(app))
        return token.toString()
    }

    /** Undoes [resolve]. Does nothing once capture was turned off, cleared or reset. */
    fun restore(token: String, now: Long = System.currentTimeMillis()) {
        if (!enabled) return
        try {
            val saved = JSONObject(token)
            if (saved.getLong("since") != catchUpSince()) return
            saved.optJSONObject("app")?.let { app ->
                val id = app.getString("id")
                write("apps", read("apps").map { if (it.getString("id") == id) app else it })
            }
            val array = saved.getJSONArray("pending")
            val items = List(array.length()) { array.getJSONObject(it) }
            val ids = items.map { it.getString("id") }.toSet()
            val merged = (read("pending").filter { it.getString("id") !in ids } + items)
                .filter { it.getLong("time") >= now - KEEP_MS }
                .sortedBy { it.getLong("time") }
                .takeLast(MAX_ITEMS)
            write("pending", merged)
        } catch (e: org.json.JSONException) {
            // A token this version cannot read restores nothing.
        }
    }

    fun clearPending() {
        restartCatchUp()
        write("pending", emptyList())
        write("seen", emptyList())
        // The previews are gone unreviewed, so undecided apps may offer one again.
        write("apps", read("apps").onEach { if (appState(it) == AppState.PENDING) it.put("previewed", false) })
    }

    /** Clears captured payments, dedup hashes, and app approvals while keeping [enabled]. */
    fun clearAll() {
        restartCatchUp()
        write("pending", emptyList())
        write("seen", emptyList())
        write("apps", emptyList())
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
        const val SINCE = "catchUpSince"
        const val MAX_APPS = 60
        const val MAX_ITEMS = 100
        const val KEEP_MS = 30L * 24 * 60 * 60 * 1000
        const val BURST_MS = 5_000L
        const val SEEN_MS = 24L * 60 * 60 * 1000
    }
}
