package com.coinpath.app.capture

/**
 * Callers waiting for the listener to bind, which Android does some time after it is asked.
 * Each is answered once: on connecting, or when its timeout passes. Main thread only.
 */
internal class ConnectionWaiters(
    private val schedule: (delayMs: Long, task: () -> Unit) -> Unit,
    private val cancelScheduled: (() -> Unit)? = null,
) {
    private val waiting = mutableListOf<(Boolean) -> Unit>()

    fun await(timeoutMs: Long, onResult: (Boolean) -> Unit) {
        waiting += onResult
        schedule(timeoutMs) { if (waiting.remove(onResult)) onResult(false) }
    }

    fun connected() {
        val ready = waiting.toList()
        waiting.clear()
        ready.forEach { it(true) }
    }

    fun cancelAll() {
        waiting.clear()
        cancelScheduled?.invoke()
    }
}
