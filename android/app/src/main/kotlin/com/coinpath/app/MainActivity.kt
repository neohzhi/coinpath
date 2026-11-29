package com.coinpath.app

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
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
}
