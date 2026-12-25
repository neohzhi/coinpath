package com.coinpath.app.capture

import org.junit.Assert.assertEquals
import org.junit.Test

class ConnectionWaitersTest {
    private val timeouts = mutableListOf<() -> Unit>()
    private val waiters = ConnectionWaiters { _, task -> timeouts += task }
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
}
