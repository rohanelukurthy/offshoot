package com.offshoot.data.storage

import com.offshoot.data.local.iosDocumentDirectory
import kotlinx.cinterop.BetaInteropApi
import kotlinx.cinterop.ExperimentalForeignApi
import kotlinx.cinterop.addressOf
import kotlinx.cinterop.useContents
import kotlinx.cinterop.usePinned
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.IO
import kotlinx.coroutines.withContext
import platform.CoreGraphics.CGRectMake
import platform.CoreGraphics.CGSizeMake
import platform.Foundation.NSData
import platform.Foundation.NSFileManager
import platform.Foundation.create
import platform.Foundation.writeToFile
import platform.UIKit.UIGraphicsImageRenderer
import platform.UIKit.UIImage
import platform.UIKit.UIImageJPEGRepresentation
import platform.posix.memcpy

@OptIn(ExperimentalForeignApi::class)
class IosPhotoStorage(
    private val rootDirectoryProvider: () -> String = ::iosDocumentDirectory,
) : PhotoStorage {
    override suspend fun save(
        snapshotId: String,
        imageBytes: ByteArray,
        thumbnailBytes: ByteArray?,
    ): StoredPhoto =
        withContext(Dispatchers.IO) {
            val rootDir = rootDirectoryProvider()
            val snapshotsDir = "$rootDir/$SNAPSHOTS_DIRECTORY"
            NSFileManager.defaultManager.createDirectoryAtPath(
                path = snapshotsDir,
                withIntermediateDirectories = true,
                attributes = null,
                error = null,
            )

            val imageRelPath = originalRelativePath(snapshotId)
            val thumbRelPath = thumbnailRelativePath(snapshotId)

            val originalData = imageBytes.toNSData()
            originalData.writeToFile(path = "$rootDir/$imageRelPath", atomically = true)

            val thumbData =
                thumbnailBytes?.toNSData()
                    ?: createThumbnailData(originalData = originalData)
            thumbData.writeToFile(path = "$rootDir/$thumbRelPath", atomically = true)

            StoredPhoto(
                imagePath = imageRelPath,
                thumbnailPath = thumbRelPath,
            )
        }

    override suspend fun delete(relativePaths: List<String>) =
        withContext(Dispatchers.IO) {
            val fileManager = NSFileManager.defaultManager
            val rootDir = rootDirectoryProvider()
            relativePaths.forEach { relPath ->
                if (relPath.isNotBlank()) {
                    val fullPath = "$rootDir/$relPath"
                    if (fileManager.fileExistsAtPath(fullPath)) {
                        fileManager.removeItemAtPath(path = fullPath, error = null)
                    }
                }
            }
        }

    override fun resolvePath(relativePath: String): String = "${rootDirectoryProvider()}/$relativePath"

    private fun createThumbnailData(
        originalData: NSData,
        maxDimension: Double = DEFAULT_THUMBNAIL_MAX_PX.toDouble(),
    ): NSData {
        val image = UIImage.imageWithData(originalData) ?: return originalData
        val (width, height) = image.size.useContents { width to height }
        if (width <= 0.0 || height <= 0.0) return originalData

        val longestSide = maxOf(width, height)
        if (longestSide <= maxDimension) {
            return UIImageJPEGRepresentation(image, 0.8) ?: originalData
        }

        val scale = maxDimension / longestSide
        val targetWidth = width * scale
        val targetHeight = height * scale
        val targetSize = CGSizeMake(targetWidth, targetHeight)

        val renderer = UIGraphicsImageRenderer(size = targetSize)
        val renderedImage =
            renderer.imageWithActions { _ ->
                image.drawInRect(CGRectMake(0.0, 0.0, targetWidth, targetHeight))
            }
        return UIImageJPEGRepresentation(renderedImage, 0.8) ?: originalData
    }
}

@OptIn(ExperimentalForeignApi::class, BetaInteropApi::class)
fun ByteArray.toNSData(): NSData {
    if (isEmpty()) return NSData()
    return usePinned { pinned ->
        NSData.create(
            bytes = pinned.addressOf(0),
            length = size.toULong(),
        )
    }
}

@OptIn(ExperimentalForeignApi::class)
fun NSData.toByteArray(): ByteArray {
    val size = length.toInt()
    if (size == 0) return ByteArray(0)
    val bytesPtr = bytes ?: return ByteArray(0)
    return ByteArray(size).apply {
        usePinned { pinned ->
            memcpy(pinned.addressOf(0), bytesPtr, length)
        }
    }
}
