package com.coinpath.app.capture

import android.app.Activity
import android.content.ComponentName
import android.content.Intent
import android.os.Build
import android.provider.Settings
import android.service.notification.NotificationListenerService
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/** Bridge for lib/features/capture/data/capture_gateway.dart. */
object CaptureChannel {
    fun register(activity: Activity, messenger: BinaryMessenger) {
        val store = CaptureStore(activity)
        MethodChannel(messenger, "com.coinpath.app/capture").setMethodCallHandler { call, result ->
            when (call.method) {
                "status" -> result.success(mapOf("enabled" to store.enabled, "access" to hasAccess(activity)))
                "setEnabled" -> {
                    val enabled = call.arguments as Boolean
                    store.enabled = enabled
                    if (enabled) {
                        if (hasAccess(activity) && Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                            NotificationListenerService.requestRebind(
                                ComponentName(activity, ExpenseNotificationListener::class.java),
                            )
                        }
                    } else {
                        ExpenseNotificationListener.requestUnbindIfConnected()
                    }
                    result.success(null)
                }
                "openAccessSettings" -> result.success(openSettings(activity))
                "apps" -> result.success(store.apps())
                "setAllowed" -> {
                    store.setAllowed(call.argument<String>("id")!!, call.argument<Boolean>("allowed")!!)
                    result.success(null)
                }
                "pending" -> result.success(store.pending())
                "remove" -> {
                    store.remove(call.arguments<List<String>>()!!)
                    result.success(null)
                }
                "clearPending" -> {
                    store.clearPending()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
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
}
