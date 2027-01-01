package com.offshoot.data.storage

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import java.io.ByteArrayOutputStream
import java.io.File
import kotlin.math.max
import kotlin.math.roundToInt

class AndroidPhotoStorage(
    context: Context,
) : PhotoStorage {
    private val rootDir: File = context.applicationContext.filesDir

    override suspend fun save(
        snapshotId: String,
        imageBytes: ByteArray,
        thumbnailBytes: ByteArray?,
    ): StoredPhoto =
        withContext(Dispatchers.IO) {
            val snapshotsDir = File(rootDir, SNAPSHOTS_DIRECTORY)
            if (!snapshotsDir.exists()) {
                snapshotsDir.mkdirs()
            }

            val imageRelPath = originalRelativePath(snapshotId)
            val thumbRelPath = thumbnailRelativePath(snapshotId)

            val imageFile = File(rootDir, imageRelPath)
            imageFile.writeBytes(imageBytes)

            val resolvedThumbBytes = thumbnailBytes ?: createThumbnailBytes(imageBytes)
            val thumbFile = File(rootDir, thumbRelPath)
            thumbFile.writeBytes(resolvedThumbBytes)

            StoredPhoto(
                imagePath = imageRelPath,
                thumbnailPath = thumbRelPath,
            )
        }

    override suspend fun delete(relativePaths: List<String>) =
        withContext(Dispatchers.IO) {
            relativePaths.forEach { relPath ->
                if (relPath.isNotBlank()) {
                    val file = File(rootDir, relPath)
                    if (file.exists()) {
                        file.delete()
                    }
                }
            }
        }

    override fun resolvePath(relativePath: String): String = File(rootDir, relativePath).absolutePath

    private fun createThumbnailBytes(imageBytes: ByteArray): ByteArray {
        val decoded = BitmapFactory.decodeByteArray(imageBytes, 0, imageBytes.size) ?: return imageBytes
        return try {
            val longestSide = max(decoded.width, decoded.height)
            val targetBitmap =
                if (longestSide > DEFAULT_THUMBNAIL_MAX_PX && longestSide > 0) {
                    val scale = DEFAULT_THUMBNAIL_MAX_PX.toFloat() / longestSide.toFloat()
                    val targetWidth = max(1, (decoded.width * scale).roundToInt())
                    val targetHeight = max(1, (decoded.height * scale).roundToInt())
                    Bitmap.createScaledBitmap(decoded, targetWidth, targetHeight, true)
                } else {
                    decoded
                }
            try {
                ByteArrayOutputStream().use { stream ->
                    targetBitmap.compress(Bitmap.CompressFormat.JPEG, 80, stream)
                    stream.toByteArray()
                }
            } finally {
                if (targetBitmap !== decoded) {
                    targetBitmap.recycle()
                }
            }
        } finally {
            decoded.recycle()
        }
    }
}
