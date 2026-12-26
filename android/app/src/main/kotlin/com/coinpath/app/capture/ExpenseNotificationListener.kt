package com.coinpath.app.capture

import android.app.Notification
import android.content.ComponentName
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Telephony
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import java.lang.ref.WeakReference

/**
 * Optional, off until the user agrees in the app. Messaging, SMS and email apps are always ignored,
 * so this can never become a way of reading messages.
 */
class ExpenseNotificationListener : NotificationListenerService() {
    override fun onNotificationPosted(sbn: StatusBarNotification) {
        val store = CaptureStore(this)
        if (!store.enabled || isExcluded(sbn)) return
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

        val expense = ExpenseParser.parse(title.take(200), body.take(1000)) ?: return

        val name = appName(sbn)
        // `when` stays the same if the app re-posts; fall back if the app leaves it unset or odd.
        val time = sbn.notification.`when`.takeIf { it in (sbn.postTime - DAY_MS)..sbn.postTime } ?: sbn.postTime
        val changed = store.recordPayment(sbn.packageName, name, expense, time, sbn.key?.hashCode())
        if (changed) notifyChanged()
    }

    override fun onListenerConnected() {
        if (!CaptureStore(this).enabled) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                requestUnbind()
            }
            return
        }
        active = WeakReference(this)
        waiters.connected()
        onConnected?.let { cb -> mainHandler.post { cb() } }
    }

    override fun onListenerDisconnected() {
        active = null
        notifyChanged()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N && CaptureStore(this).enabled) {
            requestRebind(ComponentName(this, ExpenseNotificationListener::class.java))
        }
    }

    override fun onDestroy() {
        if (active?.get() === this) active = null
        super.onDestroy()
    }

    private fun isExcluded(sbn: StatusBarNotification): Boolean {
        val n = sbn.notification
        return sbn.packageName == packageName ||
            sbn.packageName in MESSAGING_APPS ||
            sbn.packageName == Telephony.Sms.getDefaultSmsPackage(this) ||
            sbn.isOngoing ||
            n.flags and Notification.FLAG_GROUP_SUMMARY != 0 ||
            n.category in MESSAGE_CATEGORIES ||
            n.extras.getString(Notification.EXTRA_TEMPLATE)?.endsWith("MessagingStyle") == true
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
