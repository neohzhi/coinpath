package com.coinpath.app.capture

/** What the user has decided about an app that posts payment notifications. */
internal enum class AppState(val key: String) { PENDING("pending"), ALLOWED("allowed"), IGNORED("ignored") }

internal enum class CaptureAction { QUEUE, PREVIEW, DROP }

/** The rules for what is kept from each app. Pure, so they can be unit tested. */
internal object CapturePolicy {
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
