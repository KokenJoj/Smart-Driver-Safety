package kz.driversafety.smart_driver_safety

import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // keep the screen on while monitoring runs (no extra plugin needed)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "sds/screen").setMethodCallHandler { call, result ->
            if (call.method == "keepAwake") {
                if (call.arguments == true) window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                else window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                result.success(null)
            } else result.notImplemented()
        }
    }
}
