package com.coinpath.app.capture

/** What the user has decided about an app that posts payment notifications. */
internal enum class AppState(val key: String) { PENDING("pending"), ALLOWED("allowed"), IGNORED("ignored") }

internal enum class CaptureAction { QUEUE, PREVIEW, DROP }

/** The rules for what is kept from each app. Pure, so they can be unit tested. */
internal object CapturePolicy {
    /**
     * Personal messages and marketing, as `Notification.CATEGORY_*` values. Alarm, reminder and
     * the like stay readable: banks use them for payments (MAE posts "alarm").
     */
    val IGNORED_CATEGORIES = setOf("msg", "email", "call", "social", "promo", "recommendation")

    private const val CATCH_UP_MS = 24L * 60 * 60 * 1000

    /**
     * Whether a notification found on (re)connect may be read: posted after [since], and recent
     * enough that the duplicate check still remembers it.
     */
    fun canCatchUp(postTime: Long, time: Long, since: Long, now: Long): Boolean =
        postTime >= since && time >= now - CATCH_UP_MS

    /**
     * [allowed] is null when no choice was ever saved. Entries written before [key] existed
     * only have that flag, and an app without it is still waiting for a decision.
     */
    fun stateOf(key: String, allowed: Boolean?): AppState =
        AppState.values().firstOrNull { it.key == key } ?: when (allowed) {
            true -> AppState.ALLOWED
            false -> AppState.IGNORED
            null -> AppState.PENDING
        }

    /** An undecided app gets one preview, ever: dismissing it does not earn another. */
    fun actionFor(state: AppState, previewed: Boolean): CaptureAction = when (state) {
        AppState.ALLOWED -> CaptureAction.QUEUE
        AppState.IGNORED -> CaptureAction.DROP
        AppState.PENDING -> if (previewed) CaptureAction.DROP else CaptureAction.PREVIEW
    }
}
