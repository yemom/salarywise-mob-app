package com.salarywise.salarywise_ai

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.plugins.FlutterPlugin

class MainActivity : FlutterActivity() {

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Register the native SMS integration plugin so Flutter can communicate
        // with the Android SMS receiver via MethodChannel and EventChannel.
        flutterEngine.plugins.add(SmsPlugin())
    }
}
