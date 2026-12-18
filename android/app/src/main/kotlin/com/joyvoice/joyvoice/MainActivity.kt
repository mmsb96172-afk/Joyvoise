package com.joyvoice.joyvoice
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "joy/accessibility")
            .setMethodCallHandler { call, result ->
                val svc = JoyAccessibilityService.instance
                when (call.method) {
                    "isReady" -> result.success(svc != null)
                    "back"    -> result.success(svc?.goBack() ?: false)
                    "home"    -> result.success(svc?.goHome() ?: false)
                    "recents" -> result.success(svc?.recents() ?: false)
                    "clickText" -> result.success(svc?.clickByText(call.argument("text") ?: ""))
                    "typeText"  -> result.success(svc?.typeText(call.argument("text") ?: ""))
                    else -> result.notImplemented()
                }
            }
    }
}
