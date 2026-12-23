package com.hisabro.hisabro

import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.media.Ringtone
import android.media.RingtoneManager
import android.net.Uri
import android.provider.OpenableColumns
import android.provider.Settings
import androidx.core.content.FileProvider
import java.io.File

/** Its own class, so it does not clash with the providers of plugins. */
class AlarmSoundProvider : FileProvider()

/** The phone's alarm sounds and the user's own, and what is ringing now. */
class AlarmSounds(private val context: Context) {
    private var playing: Ringtone? = null
    private val folder = File(context.filesDir, "alarm_sounds")

    fun all(): List<Map<String, String>> {
        val manager = RingtoneManager(context).apply { setType(RingtoneManager.TYPE_ALARM) }
        val cursor = manager.cursor
        val own = folder.listFiles().orEmpty().filter { it.extension != "tmp" }.sortedBy { it.name }
        return own.map(::describe) + buildList {
            while (cursor.moveToNext()) {
                add(
                    mapOf(
                        "uri" to manager.getRingtoneUri(cursor.position).toString(),
                        "name" to cursor.getString(RingtoneManager.TITLE_COLUMN_INDEX),
                    ),
                )
            }
        }
    }

    /**
     * Copies [source] into the app, so the alarm still rings after the original
     * is moved or deleted. Throws when it is not playable audio.
     */
    fun add(source: Uri): Map<String, String> {
        folder.mkdirs()
        val temporary = File(folder, "new.tmp")
        try {
            context.contentResolver.openInputStream(source)!!.use { input ->
                temporary.outputStream().use { input.copyTo(it) }
            }
            val player = MediaPlayer()
            try {
                player.setDataSource(temporary.path)
                player.prepare()
            } finally {
                player.release()
            }
            val file = File(folder, fileName(source))
            check(temporary.renameTo(file)) { "Could not save the sound" }
            return describe(file)
        } finally {
            temporary.delete()
        }
    }

    private fun fileName(source: Uri): String {
        val columns = arrayOf(OpenableColumns.DISPLAY_NAME)
        val name = context.contentResolver.query(source, columns, null, null, null)?.use {
            if (it.moveToFirst()) it.getString(0) else null
        }
        return (name ?: "Ringtone").replace(Regex("[/\\\\:*?\"<>|]"), " ").trim().takeLast(80)
    }

    private fun describe(file: File): Map<String, String> {
        val uri = FileProvider.getUriForFile(context, "${context.packageName}.alarm_sounds", file)
        // The system plays notification sounds, so it must be able to read it.
        context.grantUriPermission(
            "com.android.systemui",
            uri,
            Intent.FLAG_GRANT_READ_URI_PERMISSION,
        )
        return mapOf("uri" to uri.toString(), "name" to file.nameWithoutExtension)
    }

    fun play(uri: String?) {
        stop()
        val source = uri?.let(Uri::parse) ?: Settings.System.DEFAULT_ALARM_ALERT_URI
        playing = RingtoneManager.getRingtone(context, source)?.apply {
            audioAttributes = AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_ALARM)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build()
            play()
        }
    }

    fun stop() {
        playing?.stop()
        playing = null
    }

    /** Removes alarms that are ringing. Their next times stay scheduled. */
    fun stopRinging() {
        val manager = context.getSystemService(NotificationManager::class.java)
        for (shown in manager.activeNotifications) {
            if (shown.notification.category == "alarm") manager.cancel(shown.tag, shown.id)
        }
    }
}
