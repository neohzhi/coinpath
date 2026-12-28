package com.coinpath.app.capture

import android.app.Notification
import android.content.ComponentName
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Telephony
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import android.util.Log
import java.lang.ref.WeakReference
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

/**
 * Optional, off until the user agrees in the app. Messaging, SMS and email apps are always ignored,
 * so this can never become a way of reading messages.
 */
class ExpenseNotificationListener : NotificationListenerService() {
    override fun onNotificationPosted(sbn: StatusBarNotification) {
        val store = CaptureStore(this)
        if (store.enabled && capture(store, sbn)) notifyChanged()
    }

    /** Reads payments posted while Android had the listener unbound. */
    private fun catchUp(store: CaptureStore) {
        val posted = try {
            activeNotifications?.toList().orEmpty()
        } catch (e: RuntimeException) {
            // The system can refuse or drop this call just after binding.
            Log.w(TAG, "Catch-up unavailable: ${e.javaClass.simpleName}")
            return
        }
        note("in shade: ${posted.size}")
        val since = store.catchUpSince()
        val now = System.currentTimeMillis()
        var changed = false
        // Oldest first, so a new app's preview is its first payment.
        for (sbn in posted.sortedBy(::paymentTime)) {
            if (!CapturePolicy.canCatchUp(sbn.postTime, paymentTime(sbn), since, now)) continue
            try {
                if (capture(store, sbn)) changed = true
            } catch (e: RuntimeException) {
                // One unreadable notification must not stop the rest. Its content is never logged.
                Log.w(TAG, "Skipped a notification: ${e.javaClass.simpleName}")
            }
        }
        if (changed) notifyChanged()
    }

    /** `when` stays the same if the app re-posts; fall back if the app leaves it unset or odd. */
    private fun paymentTime(sbn: StatusBarNotification): Long =
        sbn.notification.`when`.takeIf { it in (sbn.postTime - DAY_MS)..sbn.postTime } ?: sbn.postTime

    /** Returns true if the stored state changed. */
    private fun capture(store: CaptureStore, sbn: StatusBarNotification): Boolean {
        exclusionReason(sbn)?.let {
            trace(sbn) { "skipped: $it" }
            return false
        }
        val extras = sbn.notification.extras
        fun text(key: String) = extras.getCharSequence(key)?.toString().orEmpty()

        val title = text(Notification.EXTRA_TITLE_BIG).ifEmpty { text(Notification.EXTRA_TITLE) }
        val inboxLines = extras.getCharSequenceArray(Notification.EXTRA_TEXT_LINES)
            ?.mapNotNull { it?.toString()?.trim()?.takeIf(String::isNotEmpty) }
            ?.joinToString("\n")
            .orEmpty()
        val body = text(Notification.EXTRA_BIG_TEXT)
            .ifEmpty { inboxLines }
            .ifEmpty { text(Notification.EXTRA_TEXT) }

        val expense = ExpenseParser.parse(title.take(200), body.take(1000))
        if (expense == null) {
            trace(sbn) { "skipped: no payment found, title=${title.length} body=${body.length} chars" }
            return false
        }

        val stored = store.recordPayment(
            sbn.packageName,
            appName(sbn),
            expense,
            paymentTime(sbn),
            sbn.key?.hashCode(),
        )
        trace(sbn) { if (stored) "stored" else "not stored: duplicate, or app not switched on" }
        return stored
    }

    override fun onListenerConnected() {
        val store = CaptureStore(this)
        if (!store.enabled) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                requestUnbind()
            }
            return
        }
        active = WeakReference(this)
        note("listener connected")
        // Before the waiters, so their snapshot includes what was caught up.
        catchUp(store)
        waiters.connected()
        onConnected?.let { cb -> mainHandler.post { cb() } }
    }

    override fun onListenerDisconnected() {
        active = null
        note("listener disconnected")
        notifyChanged()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N && CaptureStore(this).enabled) {
            requestRebind(ComponentName(this, ExpenseNotificationListener::class.java))
        }
    }

    override fun onDestroy() {
        if (active?.get() === this) active = null
        super.onDestroy()
    }

    /** TEMPORARY diagnostic, on this device only. Never pass notification text to it. */
    private fun trace(sbn: StatusBarNotification, outcome: () -> String) =
        note("${sbn.packageName} ${outcome()}")

    private fun note(line: String) {
        val log = getSharedPreferences(DIAGNOSTICS, MODE_PRIVATE)
        val time = SimpleDateFormat("HH:mm:ss", Locale.US).format(Date())
        val lines = log.getString("lines", "").orEmpty().lines().filter(String::isNotEmpty)
        log.edit().putString("lines", (lines + "$time $line").takeLast(80).joinToString("\n")).apply()
    }

    /** Why this notification must not be read, or null if it may be. */
    private fun exclusionReason(sbn: StatusBarNotification): String? {
        val n = sbn.notification
        return when {
            sbn.packageName == packageName -> "own notification"
            sbn.packageName in MESSAGING_APPS ||
                sbn.packageName == Telephony.Sms.getDefaultSmsPackage(this) -> "messaging app"
            sbn.isOngoing -> "ongoing"
            n.flags and Notification.FLAG_GROUP_SUMMARY != 0 -> "group summary"
            n.category in MESSAGE_CATEGORIES -> "category ${n.category}"
            n.extras.getString(Notification.EXTRA_TEMPLATE)?.endsWith("MessagingStyle") == true ->
                "messaging style"
            else -> null
        }
    }

    /** The notification carries its app's info, so no package-visibility permission is needed. */
    @Suppress("DEPRECATION")
    private fun appName(sbn: StatusBarNotification): String {
        val info = sbn.notification.extras.getParcelable<android.content.pm.ApplicationInfo>("android.appInfo")
        return info?.let { packageManager.getApplicationLabel(it).toString() } ?: sbn.packageName
    }

    companion object {
        @Volatile
        private var active: WeakReference<ExpenseNotificationListener>? = null

        /** Tells the open app about a binding that arrives after it stopped waiting. */
        var onConnected: (() -> Unit)? = null

        /** Tells the open app that connection state or pending captures changed. */
        var onChanged: (() -> Unit)? = null

        private fun notifyChanged() {
            onChanged?.let { cb -> mainHandler.post { cb() } }
        }

        val isConnected: Boolean
            get() = active?.get() != null

        private val mainHandler by lazy { Handler(Looper.getMainLooper()) }
        private val waitersToken = Any()
        private val waiters = ConnectionWaiters(
            schedule = { delayMs, task ->
                mainHandler.postAtTime({ task() }, waitersToken, android.os.SystemClock.uptimeMillis() + delayMs)
            },
            cancelScheduled = { mainHandler.removeCallbacksAndMessages(waitersToken) },
        )

        /** Calls [onResult] on the main thread once bound, or with false after [timeoutMs]. */
        fun awaitConnection(timeoutMs: Long, onResult: (Boolean) -> Unit) {
            if (isConnected) onResult(true) else waiters.await(timeoutMs, onResult)
        }

        fun cancelWaiters() {
            waiters.cancelAll()
        }

        fun requestUnbindIfConnected() {
            val current = active?.get()
            active = null
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                current?.requestUnbind()
            }
        }

        private const val TAG = "CoinpathCapture"
        const val DIAGNOSTICS = "capture_diagnostics"
        private const val DAY_MS = 24L * 60 * 60 * 1000
        val MESSAGE_CATEGORIES = setOf(
            Notification.CATEGORY_MESSAGE,
            Notification.CATEGORY_EMAIL,
            Notification.CATEGORY_CALL,
            Notification.CATEGORY_SOCIAL,
            Notification.CATEGORY_PROMO,
            Notification.CATEGORY_RECOMMENDATION,
            Notification.CATEGORY_REMINDER,
            Notification.CATEGORY_ALARM,
            Notification.CATEGORY_ERROR,
        )
        val MESSAGING_APPS = setOf(
            "com.google.android.gm", "com.microsoft.office.outlook", "com.yahoo.mobile.client.android.mail",
            "com.whatsapp", "com.whatsapp.w4b", "org.telegram.messenger", "org.thoughtcrime.securesms",
            "com.facebook.orca", "com.facebook.katana", "com.instagram.android", "com.tencent.mm",
            "jp.naver.line.android", "com.viber.voip", "com.discord", "com.Slack", "com.microsoft.teams",
            "com.google.android.apps.messaging", "com.samsung.android.messaging",
            "com.samsung.android.email.provider", "ch.protonmail.android", "com.fsck.k9",
            "net.thunderbird.android", "com.facebook.mlite", "com.google.android.apps.dynamite",
            "com.snapchat.android", "com.kakao.talk", "com.zing.zalo",
        )
    }
}
