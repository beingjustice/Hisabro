package com.hisabro.hisabro

import android.content.pm.PackageManager
import android.net.Uri
import androidx.activity.result.contract.ActivityResultContracts
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import kotlin.concurrent.thread

class MainActivity : FlutterFragmentActivity() {
    private val sounds by lazy { AlarmSounds(applicationContext) }
    private var picking: MethodChannel.Result? = null
    private val picker =
        registerForActivityResult(ActivityResultContracts.GetContent(), ::onPicked)

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "hisabro/update")
            .setMethodCallHandler { call, result ->
                val update = AppUpdate(this)
                try {
                    when (call.method) {
                        "version" -> result.success(update.version())
                        "install" -> {
                            update.install(call.arguments as String)
                            result.success(null)
                        }
                        else -> result.notImplemented()
                    }
                } catch (e: Exception) {
                    result.error("update", e.message, null)
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "hisabro/lock")
            .setMethodCallHandler { call, result ->
                if (call.method != "sensors") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                // The names of the constants only exist from Android 10 on.
                result.success(
                    listOf(
                        "fingerprint" to PackageManager.FEATURE_FINGERPRINT,
                        "face" to "android.hardware.biometrics.face",
                    ).filter { packageManager.hasSystemFeature(it.second) }.map { it.first }
                )
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "hisabro/alarm_sounds")
            .setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "all" -> result.success(sounds.all())
                        "play" -> {
                            sounds.play(call.arguments as String?)
                            result.success(null)
                        }
                        "stop" -> {
                            sounds.stop()
                            result.success(null)
                        }
                        "stopRinging" -> {
                            sounds.stopRinging()
                            result.success(null)
                        }
                        "pick" -> {
                            picking?.success(null)
                            picking = result
                            picker.launch("audio/*")
                        }
                        else -> result.notImplemented()
                    }
                } catch (e: Exception) {
                    if (picking === result) picking = null
                    result.error("sound", e.message, null)
                }
            }
    }

    private fun onPicked(source: Uri?) {
        val result = picking ?: return
        picking = null
        if (source == null) {
            result.success(null)
            return
        }
        thread {
            val added = runCatching { sounds.add(source) }
            runOnUiThread {
                added.fold(result::success) { result.error("sound", it.message, null) }
            }
        }
    }

    override fun onPause() {
        sounds.stop()
        super.onPause()
    }
}
