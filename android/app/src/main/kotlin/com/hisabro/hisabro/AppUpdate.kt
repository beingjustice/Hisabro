package com.hisabro.hisabro

import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageInstaller
import android.os.Build
import androidx.core.content.FileProvider
import androidx.core.content.pm.PackageInfoCompat
import java.io.File

/** Its own class, so it does not clash with the providers of plugins. */
class UpdateProvider : FileProvider()

class AppUpdate(private val context: Context) {
    fun version(): Map<String, Any> {
        val info = context.packageManager.getPackageInfo(context.packageName, 0)
        return mapOf(
            "code" to PackageInfoCompat.getLongVersionCode(info).toInt(),
            "name" to (info.versionName ?: ""),
        )
    }

    /** The file this app was installed from. */
    fun source(): String = context.applicationInfo.sourceDir

    /**
     * From Android 12 on an app may update itself without another question. Android
     * only accepts a file signed with the same key. Takes a moment, so not for the
     * main thread.
     */
    fun install(path: String) {
        val file = File(path)
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return askToInstall(file)
        val installer = context.packageManager.packageInstaller
        val id = installer.createSession(
            PackageInstaller.SessionParams(PackageInstaller.SessionParams.MODE_FULL_INSTALL).apply {
                setAppPackageName(context.packageName)
                setSize(file.length())
                setRequireUserAction(PackageInstaller.SessionParams.USER_ACTION_NOT_REQUIRED)
            },
        )
        try {
            installer.openSession(id).use { session ->
                session.openWrite("hisabro", 0, file.length()).use { out ->
                    file.inputStream().use { it.copyTo(out) }
                    session.fsync(out)
                }
                // Android adds the result to this intent, so it must be mutable.
                val result = PendingIntent.getBroadcast(
                    context,
                    id,
                    Intent(context, InstallResult::class.java).putExtra(PATH, path),
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_MUTABLE,
                )
                session.commit(result.intentSender)
            }
        } catch (e: Exception) {
            runCatching { installer.abandonSession(id) }
            askToInstall(file)
        }
    }

    /** Opens Android's own question whether to install. */
    fun askToInstall(file: File) {
        val uri = FileProvider.getUriForFile(context, "${context.packageName}.update", file)
        context.startActivity(
            Intent(Intent.ACTION_VIEW)
                .setDataAndType(uri, "application/vnd.android.package-archive")
                .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
        )
    }

    companion object {
        const val PATH = "path"
    }
}
