package com.coinpath.app

import android.content.Intent
import android.os.Bundle
import com.coinpath.app.capture.CaptureChannel
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    private var captureChannel: CaptureChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        captureChannel?.unregister()
        captureChannel = CaptureChannel(this, flutterEngine.dartExecutor.binaryMessenger)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        captureChannel?.unregister()
        captureChannel = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        // A home-screen widget tap is a one-shot request (for example "log this
        // template"). When Android re-creates the activity from Recents or after
        // the process was killed, it replays the ORIGINAL launch intent. Drop the
        // widget link in that case so an old tap can never run a second time.
        val replayed = savedInstanceState != null ||
            (intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY) != 0
        if (replayed && intent.data?.scheme == "coinpath") {
            intent = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
        }
        super.onCreate(savedInstanceState)
    }

    // The tap that wakes a killed-but-restorable app arrives HERE, right after
    // onCreate, as a "new intent" for the restored activity. The home_widget
    // plugin can only forward it to Dart while Dart is already listening, and at
    // this moment Dart has not started yet, so the tap would be lost (the app
    // opens and nothing happens). Keeping it as the activity's current intent
    // lets Dart read it on startup (HomeWidget.initiallyLaunchedFromHomeWidget).
    // If Dart IS already listening it also gets the tap from the plugin, and
    // HomeWidgetHost ignores the same link arriving twice.
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
    }
}
