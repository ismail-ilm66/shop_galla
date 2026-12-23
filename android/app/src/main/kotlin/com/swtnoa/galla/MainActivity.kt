package com.swtnoa.galla

import android.content.Context
import android.telephony.TelephonyManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// FlutterFragmentActivity is required by local_auth (fingerprint unlock).
class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "galla/device")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    // SIM / network country need no permission (brief §11).
                    "countries" -> {
                        val tm = getSystemService(Context.TELEPHONY_SERVICE) as? TelephonyManager
                        result.success(
                            mapOf(
                                "sim" to tm?.simCountryIso?.takeIf { it.isNotBlank() },
                                "network" to tm?.networkCountryIso?.takeIf { it.isNotBlank() },
                            ),
                        )
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
