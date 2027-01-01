package com.offshoot.data.storage

const val SNAPSHOTS_DIRECTORY = "snapshots"
const val DEFAULT_THUMBNAIL_MAX_PX = 480

data class StoredPhoto(
    val imagePath: String,
    val thumbnailPath: String,
)

interface PhotoStorage {
    suspend fun save(
        snapshotId: String,
        imageBytes: ByteArray,
        thumbnailBytes: ByteArray? = null,
    ): StoredPhoto

    suspend fun delete(relativePaths: List<String>)

    fun resolvePath(relativePath: String): String
}

internal fun originalRelativePath(snapshotId: String): String = "$SNAPSHOTS_DIRECTORY/$snapshotId.jpg"

internal fun thumbnailRelativePath(snapshotId: String): String = "$SNAPSHOTS_DIRECTORY/${snapshotId}_thumb.jpg"
