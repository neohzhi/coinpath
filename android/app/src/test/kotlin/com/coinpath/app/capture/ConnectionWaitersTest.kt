package com.coinpath.app.capture

import org.junit.Assert.assertEquals
import org.junit.Test

class ConnectionWaitersTest {
    private val timeouts = mutableListOf<() -> Unit>()
    private var cancelled = 0
    private val waiters = ConnectionWaiters(
        schedule = { _, task -> timeouts += task },
        cancelScheduled = { cancelled++ },
    )
    private val results = mutableListOf<Boolean>()

    @Test
    fun answersOnceWhenConnectedBeforeTheTimeout() {
        waiters.await(1) { results += it }
        waiters.connected()
        timeouts.forEach { it() }
        assertEquals(listOf(true), results)
    }

    @Test
    fun answersOnceWhenTheTimeoutComesFirst() {
        waiters.await(1) { results += it }
        timeouts.forEach { it() }
        waiters.connected()
        assertEquals(listOf(false), results)
    }

    @Test
    fun cancelAllDropsPendingWaitersAndInvokesCancelCallback() {
        waiters.await(1) { results += it }
        waiters.cancelAll()
        timeouts.forEach { it() }
        waiters.connected()
        assertEquals(emptyList<Boolean>(), results)
        assertEquals(1, cancelled)
    }
}
