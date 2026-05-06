package com.extrawest.shchypailo.dailywatertracker

import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    /**
     * Fix for go_router cold-start assertion:
     * Some Android launches (notably from notification taps / certain intents) may provide an initial
     * route name that does not start with '/', which trips go_router's matcher.
     *
     * We force a stable initial route for this app.
     */
    override fun getInitialRoute(): String {
        return "/splash"
    }
}

