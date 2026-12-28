package com.hisabro.hisabro

import android.app.ActivityManager
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.print.PrintManager
import androidx.activity.result.contract.ActivityResultContracts
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import kotlin.concurrent.thread

class MainActivity : FlutterFragmentActivity() {
    private val sounds by lazy { AlarmSounds(applicationContext) }
    private var picking: MethodChannel.Result? = null
    private val picker =
        registerForActivityResult(ActivityResultContracts.GetContent(), ::onPicked)

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        useFastestScreen()
    }

    /** Many phones show apps at 60 pictures a second unless they ask for 90 or 120. */
    private fun useFastestScreen() {
        @Suppress("DEPRECATION")
        val screen =
            (if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) display
            else windowManager.defaultDisplay) ?: return
        val now = screen.mode
        val fastest = screen.supportedModes
            .filter {
                it.physicalWidth == now.physicalWidth && it.physicalHeight == now.physicalHeight
            }
            .maxByOrNull { it.refreshRate } ?: return
        window.attributes =
            window.attributes.apply { preferredDisplayModeId = fastest.modeId }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "hisabro/update")
            .setMethodCallHandler { call, result ->
                val update = AppUpdate(this)
                try {
                    when (call.method) {
                        "version" -> result.success(update.version())
                        "processors" -> result.success(Build.SUPPORTED_ABIS.toList())
                        "source" -> result.success(update.source())
                        "install" -> thread {
                            val done = runCatching { update.install(call.arguments as String) }
                            runOnUiThread {
                                done.fold(
                                    { result.success(null) },
                                    { result.error("update", it.message, null) },
                                )
                            }
                        }
                        else -> result.notImplemented()
                    }
                } catch (e: Exception) {
                    result.error("update", e.message, null)
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "hisabro/print")
            .setMethodCallHandler { call, result ->
                if (call.method != "pdf") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                try {
                    val file = File(call.arguments as String)
                    getSystemService(PrintManager::class.java)
                        .print(file.nameWithoutExtension, PdfPrinter(file), null)
                    result.success(null)
                } catch (e: Exception) {
                    result.error("print", e.message, null)
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "hisabro/save")
            .setMethodCallHandler { call, result ->
                if (call.method != "save") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                try {
                    val file = File(call.argument<String>("path")!!)
                    result.success(saveForUser(this, file, call.argument<String>("type")!!))
                } catch (e: Exception) {
                    result.error("save", e.message, null)
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "hisabro/screen")
            .setMethodCallHandler { call, result ->
                if (call.method == "canBlur") {
                    result.success(!getSystemService(ActivityManager::class.java).isLowRamDevice)
                } else {
                    result.notImplemented()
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
