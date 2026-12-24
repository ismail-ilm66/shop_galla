package com.swtnoa.galla

import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.telephony.TelephonyManager
import androidx.core.content.FileProvider
import java.io.File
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
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "galla/share")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "whatsapp" -> result.success(
                        sendToWhatsApp(
                            call.argument<String>("path")!!,
                            call.argument<String>("mime")!!,
                            call.argument<String>("phone"),
                            call.argument<String>("text"),
                        ),
                    )
                    "whatsappInstalled" -> result.success(whatsAppPackage() != null)
                    else -> result.notImplemented()
                }
            }
    }

    private fun whatsAppPackage(): String? =
        listOf("com.whatsapp", "com.whatsapp.w4b").firstOrNull { pkg ->
            try {
                packageManager.getPackageInfo(pkg, 0)
                true
            } catch (e: Exception) {
                false
            }
        }

    /**
     * Sends a file straight into one chat: WhatsApp (or WhatsApp Business)
     * with the unofficial `jid` extra (brief §10.3). Returns false when
     * WhatsApp is missing or refuses, so Dart falls back to the share sheet.
     */
    private fun sendToWhatsApp(path: String, mime: String, phone: String?, text: String?): Boolean {
        val pkg = whatsAppPackage() ?: return false
        return try {
            val uri = FileProvider.getUriForFile(this, "$packageName.galla.share", File(path))
            val intent = Intent(Intent.ACTION_SEND).apply {
                type = mime
                setPackage(pkg)
                putExtra(Intent.EXTRA_STREAM, uri)
                if (!text.isNullOrBlank()) putExtra(Intent.EXTRA_TEXT, text)
                // Digits only, with country code: 923001234567@s.whatsapp.net
                val digits = phone?.filter { it.isDigit() }
                if (!digits.isNullOrEmpty()) putExtra("jid", "$digits@s.whatsapp.net")
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }
            startActivity(intent)
            true
        } catch (e: ActivityNotFoundException) {
            false
        } catch (e: IllegalArgumentException) {
            false
        }
    }
}
