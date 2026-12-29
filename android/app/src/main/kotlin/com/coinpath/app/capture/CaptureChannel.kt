package com.coinpath.app.capture

import android.app.Activity
import android.content.ComponentName
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import android.service.notification.NotificationListenerService
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/** Bridge for lib/features/capture/data/capture_gateway.dart. */
class CaptureChannel(
    private val activity: Activity,
    messenger: BinaryMessenger,
) {
    private val store = CaptureStore(activity)
    private val channel = MethodChannel(messenger, "com.coinpath.app/capture")
    private val onConnectedCallback: () -> Unit = { channel.invokeMethod("connected", null) }
    private val onChangedCallback: () -> Unit = { channel.invokeMethod("changed", null) }

    init {
        ExpenseNotificationListener.onConnected = onConnectedCallback
        ExpenseNotificationListener.onChanged = onChangedCallback
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "snapshot" -> {
                    fun reply(connected: Boolean) = result.success(
                        mapOf(
                            "status" to statusMap(connected),
                            "apps" to store.apps(),
                            "pending" to store.pending(),
                        ),
                    )
                    if (store.enabled && hasAccess(activity)) {
                        whenRebound(activity, STATUS_REBIND_TIMEOUT_MS, ::reply)
                    } else {
                        reply(ExpenseNotificationListener.isConnected)
                    }
                }
                "status" -> {
                    // Read when replying: the user may change either while we wait.
                    fun reply(connected: Boolean) = result.success(statusMap(connected))
                    if (store.enabled && hasAccess(activity)) {
                        whenRebound(activity, STATUS_REBIND_TIMEOUT_MS, ::reply)
                    } else {
                        reply(ExpenseNotificationListener.isConnected)
                    }
                }
                "setEnabled" -> {
                    val enabled = call.arguments as Boolean
                    store.enabled = enabled
                    if (enabled) {
                        if (hasAccess(activity)) requestRebind(activity)
                    } else {
                        ExpenseNotificationListener.requestUnbindIfConnected()
                    }
                    result.success(null)
                }
                "reconnect" -> {
                    if (store.enabled && hasAccess(activity)) {
                        whenRebound(activity, RECONNECT_TIMEOUT_MS) { result.success(it) }
                    } else {
                        result.success(false)
                    }
                }
                "openAccessSettings" -> result.success(openSettings(activity))
                "openAppDetails" -> result.success(openAppDetails(activity))
                "apps" -> result.success(store.apps())
                "setAllowed" -> {
                    store.setAllowed(call.argument<String>("id")!!, call.argument<Boolean>("allowed")!!)
                    result.success(null)
                }
                "pending" -> result.success(store.pending())
                "resolve" -> result.success(
                    store.resolve(
                        call.argument<List<String>>("ids")!!,
                        call.argument<String>("appId"),
                        call.argument<Boolean>("allowed")!!,
                    ),
                )
                "restore" -> {
                    store.restore(call.arguments as String)
                    result.success(null)
                }
                "clearPending" -> {
                    store.clearPending()
                    result.success(null)
                }
                "clearAll" -> {
                    store.clearAll()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    /** Drops the link to an engine that is going away. */
    fun unregister() {
        channel.setMethodCallHandler(null)
        if (ExpenseNotificationListener.onConnected === onConnectedCallback) {
            ExpenseNotificationListener.onConnected = null
            ExpenseNotificationListener.cancelWaiters()
        }
        if (ExpenseNotificationListener.onChanged === onChangedCallback) {
            ExpenseNotificationListener.onChanged = null
        }
    }

    private fun statusMap(connected: Boolean) = mapOf(
        "enabled" to store.enabled,
        "access" to hasAccess(activity),
        "connected" to connected,
    )

    /** Asks Android to bind the listener if it has not, and reports once it has or gives up. */
    private fun whenRebound(activity: Activity, timeoutMs: Long, onResult: (Boolean) -> Unit) {
        if (!ExpenseNotificationListener.isConnected) requestRebind(activity)
        ExpenseNotificationListener.awaitConnection(timeoutMs, onResult)
    }

    private fun requestRebind(activity: Activity) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            NotificationListenerService.requestRebind(
                ComponentName(activity, ExpenseNotificationListener::class.java),
            )
        }
    }

    private fun hasAccess(activity: Activity): Boolean {
        val mine = ComponentName(activity, ExpenseNotificationListener::class.java)
        val enabled = Settings.Secure.getString(activity.contentResolver, "enabled_notification_listeners")
        return enabled.orEmpty().split(':').any { ComponentName.unflattenFromString(it) == mine }
    }

    private fun openSettings(activity: Activity): Boolean = try {
        activity.startActivity(Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS))
        true
    } catch (e: android.content.ActivityNotFoundException) {
        false
    }

    private fun openAppDetails(activity: Activity): Boolean = try {
        activity.startActivity(
            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS)
                .setData(Uri.fromParts("package", activity.packageName, null)),
        )
        true
    } catch (e: android.content.ActivityNotFoundException) {
        false
    }

    companion object {
        private const val STATUS_REBIND_TIMEOUT_MS = 400L
        private const val RECONNECT_TIMEOUT_MS = 2_000L
    }
}
