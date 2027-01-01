package com.offshoot.data.repository

import com.offshoot.analytics.AnalyticsTracker
import com.offshoot.analytics.trackPlantingCreated
import com.offshoot.analytics.trackSnapshotCaptured
import com.offshoot.analytics.trackSpaceCreated
import com.offshoot.data.local.PlantingDao
import com.offshoot.data.local.PlantingEntity
import com.offshoot.data.local.SnapshotDao
import com.offshoot.data.local.SnapshotEntity
import com.offshoot.data.local.SpaceDao
import com.offshoot.data.local.SpaceEntity
import com.offshoot.data.storage.PhotoStorage
import com.offshoot.domain.model.ArrangementStyle
import com.offshoot.domain.model.Planting
import com.offshoot.domain.model.PlantingSummary
import com.offshoot.domain.model.Snapshot
import com.offshoot.domain.model.Space
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.map

class GardenRepository(
    private val spaceDao: SpaceDao,
    private val plantingDao: PlantingDao,
    private val snapshotDao: SnapshotDao,
    private val photoStorage: PhotoStorage,
    private val analyticsTracker: AnalyticsTracker,
    private val clock: AppClock = SystemAppClock(),
    private val idGenerator: IdGenerator = UuidGenerator(),
) {
    fun observeSpaces(): Flow<List<Space>> =
        spaceDao.observeAll().map { entities ->
            entities.map(SpaceEntity::toDomain)
        }

    fun observePlantings(spaceId: String? = null): Flow<List<Planting>> {
        val source =
            if (spaceId == null) {
                plantingDao.observeAll()
            } else {
                plantingDao.observeBySpace(spaceId)
            }
        return source.map { entities -> entities.map(PlantingEntity::toDomain) }
    }

    fun observePlantingSummaries(spaceId: String? = null): Flow<List<PlantingSummary>> {
        val plantingsFlow = observePlantings(spaceId)
        return combine(
            observeSpaces(),
            plantingsFlow,
            snapshotDao.observeAll(),
        ) { spaces, plantings, snapshotEntities ->
            val spacesById = spaces.associateBy { it.id }
            val snapshotsByPlanting =
                snapshotEntities
                    .map(SnapshotEntity::toDomain)
                    .groupBy { it.plantingId }

            plantings.map { planting ->
                val plantingSnapshots = snapshotsByPlanting[planting.id].orEmpty()
                PlantingSummary(
                    planting = planting,
                    spaceName = spacesById[planting.spaceId]?.name.orEmpty(),
                    latestSnapshot = plantingSnapshots.firstOrNull(),
                    baselineSnapshot = plantingSnapshots.firstOrNull { it.isBaseline },
                    snapshotCount = plantingSnapshots.size,
                )
            }
        }
    }

    fun observePlanting(plantingId: String): Flow<Planting?> =
        plantingDao.observeById(plantingId).map { entity -> entity?.toDomain() }

    fun observeSnapshots(plantingId: String): Flow<List<Snapshot>> =
        snapshotDao.observeByPlanting(plantingId).map { entities ->
            entities.map(SnapshotEntity::toDomain)
        }

    suspend fun createSpace(name: String): Space {
        val trimmedName = name.trim()
        require(trimmedName.isNotEmpty()) { "Space name cannot be blank." }

        val now = clock.nowEpochMillis()
        val entity =
            SpaceEntity(
                id = idGenerator.nextId(),
                name = trimmedName,
                createdAt = now,
                updatedAt = now,
            )
        spaceDao.upsert(entity)
        analyticsTracker.trackSpaceCreated()
        return entity.toDomain()
    }

    suspend fun renameSpace(
        spaceId: String,
        name: String,
    ) {
        val trimmedName = name.trim()
        require(trimmedName.isNotEmpty()) { "Space name cannot be blank." }

        val existing = spaceDao.getById(spaceId) ?: return
        spaceDao.upsert(
            existing.copy(
                name = trimmedName,
                updatedAt = clock.nowEpochMillis(),
            ),
        )
    }

    suspend fun deleteSpace(spaceId: String) {
        val descendantSnapshots = snapshotDao.getBySpace(spaceId)
        val filePaths =
            descendantSnapshots
                .flatMap { listOf(it.imagePath, it.thumbnailPath) }
                .distinct()

        spaceDao.deleteById(spaceId)
        if (filePaths.isNotEmpty()) {
            photoStorage.delete(filePaths)
        }
    }

    suspend fun createPlanting(
        spaceId: String,
        name: String,
        arrangementStyle: ArrangementStyle,
        speciesLabel: String? = null,
    ): Planting {
        val trimmedName = name.trim()
        require(trimmedName.isNotEmpty()) { "Planting name cannot be blank." }
        requireNotNull(spaceDao.getById(spaceId)) { "Space not found: $spaceId" }

        val now = clock.nowEpochMillis()
        val normalizedSpecies = speciesLabel?.trim()?.takeIf { it.isNotEmpty() }
        val entity =
            PlantingEntity(
                id = idGenerator.nextId(),
                spaceId = spaceId,
                name = trimmedName,
                arrangementStyle = arrangementStyle,
                speciesLabel = normalizedSpecies,
                createdAt = now,
                updatedAt = now,
            )
        plantingDao.upsert(entity)
        analyticsTracker.trackPlantingCreated(arrangementStyle = arrangementStyle)
        return entity.toDomain()
    }

    suspend fun updatePlanting(
        plantingId: String,
        spaceId: String,
        name: String,
        arrangementStyle: ArrangementStyle,
        speciesLabel: String? = null,
    ) {
        val trimmedName = name.trim()
        require(trimmedName.isNotEmpty()) { "Planting name cannot be blank." }
        requireNotNull(spaceDao.getById(spaceId)) { "Space not found: $spaceId" }

        val existing = plantingDao.getById(plantingId) ?: return
        val normalizedSpecies = speciesLabel?.trim()?.takeIf { it.isNotEmpty() }
        plantingDao.upsert(
            existing.copy(
                spaceId = spaceId,
                name = trimmedName,
                arrangementStyle = arrangementStyle,
                speciesLabel = normalizedSpecies,
                updatedAt = clock.nowEpochMillis(),
            ),
        )
    }

    suspend fun deletePlanting(plantingId: String) {
        val snapshots = snapshotDao.getByPlanting(plantingId)
        val filePaths =
            snapshots
                .flatMap { listOf(it.imagePath, it.thumbnailPath) }
                .distinct()

        plantingDao.deleteById(plantingId)
        if (filePaths.isNotEmpty()) {
            photoStorage.delete(filePaths)
        }
    }

    suspend fun addSnapshot(
        plantingId: String,
        imageBytes: ByteArray,
        note: String = "",
        capturedAt: Long? = null,
        thumbnailBytes: ByteArray? = null,
    ): Snapshot {
        require(imageBytes.isNotEmpty()) { "Snapshot image cannot be empty." }
        val planting = requireNotNull(plantingDao.getById(plantingId)) { "Planting not found: $plantingId" }

        val now = clock.nowEpochMillis()
        val snapshotId = idGenerator.nextId()
        val storedPhoto =
            photoStorage.save(
                snapshotId = snapshotId,
                imageBytes = imageBytes,
                thumbnailBytes = thumbnailBytes,
            )

        val trimmedNote = note.trim()
        val entity =
            try {
                val isFirstSnapshot = snapshotDao.countByPlanting(plantingId) == 0
                val snapshotEntity =
                    SnapshotEntity(
                        id = snapshotId,
                        plantingId = plantingId,
                        imagePath = storedPhoto.imagePath,
                        thumbnailPath = storedPhoto.thumbnailPath,
                        note = trimmedNote,
                        isBaseline = isFirstSnapshot,
                        capturedAt = capturedAt ?: now,
                        createdAt = now,
                    )
                snapshotDao.upsert(snapshotEntity)
                plantingDao.upsert(planting.copy(updatedAt = now))
                snapshotEntity
            } catch (error: Throwable) {
                photoStorage.delete(listOf(storedPhoto.imagePath, storedPhoto.thumbnailPath).distinct())
                throw error
            }

        analyticsTracker.trackSnapshotCaptured(
            isBaseline = entity.isBaseline,
            hasNote = trimmedNote.isNotEmpty(),
        )
        return entity.toDomain()
    }

    suspend fun updateSnapshotNote(
        snapshotId: String,
        note: String,
    ) {
        snapshotDao.updateNote(id = snapshotId, note = note.trim())
    }

    suspend fun setBaselineSnapshot(
        plantingId: String,
        snapshotId: String,
    ) {
        val target = snapshotDao.getById(snapshotId) ?: return
        if (target.plantingId != plantingId) return

        snapshotDao.clearBaselineForPlanting(plantingId)
        snapshotDao.setBaseline(id = snapshotId, isBaseline = true)
    }

    suspend fun deleteSnapshot(snapshotId: String) {
        val existing = snapshotDao.getById(snapshotId) ?: return
        snapshotDao.deleteById(snapshotId)
        photoStorage.delete(listOf(existing.imagePath, existing.thumbnailPath).distinct())

        if (existing.isBaseline) {
            val remaining = snapshotDao.getByPlanting(existing.plantingId)
            val nextBaseline = remaining.firstOrNull()
            if (nextBaseline != null) {
                snapshotDao.setBaseline(id = nextBaseline.id, isBaseline = true)
            }
        }
    }

    fun resolvePhotoPath(relativePath: String): String = photoStorage.resolvePath(relativePath)
}

private fun SpaceEntity.toDomain(): Space =
    Space(
        id = id,
        name = name,
        createdAt = createdAt,
        updatedAt = updatedAt,
    )

private fun PlantingEntity.toDomain(): Planting =
    Planting(
        id = id,
        spaceId = spaceId,
        name = name,
        arrangementStyle = arrangementStyle,
        speciesLabel = speciesLabel,
        createdAt = createdAt,
        updatedAt = updatedAt,
    )

private fun SnapshotEntity.toDomain(): Snapshot =
    Snapshot(
        id = id,
        plantingId = plantingId,
        imagePath = imagePath,
        thumbnailPath = thumbnailPath,
        note = note,
        isBaseline = isBaseline,
        capturedAt = capturedAt,
        createdAt = createdAt,
    )
