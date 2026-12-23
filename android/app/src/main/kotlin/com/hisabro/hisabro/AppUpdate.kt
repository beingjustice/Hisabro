package com.hisabro.hisabro

import android.content.Context
import android.content.Intent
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

    /** Android asks the user, and only accepts a file signed with the same key. */
    fun install(path: String) {
        val file =
            FileProvider.getUriForFile(context, "${context.packageName}.update", File(path))
        context.startActivity(
            Intent(Intent.ACTION_VIEW)
                .setDataAndType(file, "application/vnd.android.package-archive")
                .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
        )
    }
}
