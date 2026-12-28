package com.hisabro.hisabro

import android.content.ContentValues
import android.content.Context
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import java.io.File
import java.io.IOException

/**
 * Copies [file] to the gallery, or to the downloads when it is no picture.
 * Returns false before Android 10, where this would need a permission.
 */
fun saveForUser(context: Context, file: File, type: String): Boolean {
    if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return false
    val isPicture = type.startsWith("image/")
    val folder =
        if (isPicture) Environment.DIRECTORY_PICTURES else Environment.DIRECTORY_DOWNLOADS
    val values = ContentValues().apply {
        put(MediaStore.MediaColumns.DISPLAY_NAME, file.name)
        put(MediaStore.MediaColumns.MIME_TYPE, type)
        put(MediaStore.MediaColumns.RELATIVE_PATH, "$folder/Hisabro")
        put(MediaStore.MediaColumns.IS_PENDING, 1)
    }
    val store = context.contentResolver
    val saved = store.insert(
        if (isPicture) MediaStore.Images.Media.EXTERNAL_CONTENT_URI
        else MediaStore.Downloads.EXTERNAL_CONTENT_URI,
        values,
    ) ?: throw IOException("No place to save")
    try {
        val output = store.openOutputStream(saved) ?: throw IOException("Cannot write")
        output.use { to -> file.inputStream().use { it.copyTo(to) } }
        values.clear()
        values.put(MediaStore.MediaColumns.IS_PENDING, 0)
        store.update(saved, values, null, null)
    } catch (e: Exception) {
        store.delete(saved, null, null)
        throw e
    }
    return true
}
