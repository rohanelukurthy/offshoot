package com.offshoot.fakes

import com.offshoot.analytics.AnalyticsTracker
import com.offshoot.data.local.PlantingDao
import com.offshoot.data.local.PlantingEntity
import com.offshoot.data.local.SettingsRepository
import com.offshoot.data.local.SnapshotDao
import com.offshoot.data.local.SnapshotEntity
import com.offshoot.data.local.SpaceDao
import com.offshoot.data.local.SpaceEntity
import com.offshoot.data.repository.AppClock
import com.offshoot.data.repository.IdGenerator
import com.offshoot.data.storage.PhotoStorage
import com.offshoot.data.storage.StoredPhoto
import com.offshoot.domain.model.AppSettings
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.flow.update

class InMemoryGardenStore {
    val spaces = MutableStateFlow<List<SpaceEntity>>(emptyList())
    val plantings = MutableStateFlow<List<PlantingEntity>>(emptyList())
    val snapshots = MutableStateFlow<List<SnapshotEntity>>(emptyList())
    var failNextSnapshotUpsert: Boolean = false

    val spaceDao: SpaceDao = FakeSpaceDao(this)
    val plantingDao: PlantingDao = FakePlantingDao(this)
    val snapshotDao: SnapshotDao = FakeSnapshotDao(this)
}

class FakeSpaceDao(
    private val store: InMemoryGardenStore,
) : SpaceDao {
    override fun observeAll(): Flow<List<SpaceEntity>> =
        store.spaces.map { list ->
            list.sortedWith(compareBy<SpaceEntity> { it.createdAt }.thenBy { it.name.lowercase() })
        }

    override suspend fun getById(id: String): SpaceEntity? = store.spaces.value.firstOrNull { it.id == id }

    override suspend fun upsert(space: SpaceEntity) {
        store.spaces.update { current ->
            current.filterNot { it.id == space.id } + space
        }
    }

    override suspend fun deleteById(id: String) {
        val removedPlantingIds =
            store.plantings.value
                .filter { it.spaceId == id }
                .map { it.id }
                .toSet()
        store.spaces.update { current -> current.filterNot { it.id == id } }
        store.plantings.update { current -> current.filterNot { it.spaceId == id } }
        store.snapshots.update { current -> current.filterNot { it.plantingId in removedPlantingIds } }
    }
}

class FakePlantingDao(
    private val store: InMemoryGardenStore,
) : PlantingDao {
    override fun observeAll(): Flow<List<PlantingEntity>> =
        store.plantings.map { list ->
            list.sortedWith(compareByDescending<PlantingEntity> { it.updatedAt }.thenByDescending { it.createdAt })
        }

    override fun observeBySpace(spaceId: String): Flow<List<PlantingEntity>> =
        observeAll().map { list -> list.filter { it.spaceId == spaceId } }

    override fun observeById(id: String): Flow<PlantingEntity?> =
        store.plantings.map { list -> list.firstOrNull { it.id == id } }

    override suspend fun getById(id: String): PlantingEntity? = store.plantings.value.firstOrNull { it.id == id }

    override suspend fun upsert(planting: PlantingEntity) {
        store.plantings.update { current ->
            current.filterNot { it.id == planting.id } + planting
        }
    }

    override suspend fun deleteById(id: String) {
        store.plantings.update { current -> current.filterNot { it.id == id } }
        store.snapshots.update { current -> current.filterNot { it.plantingId == id } }
    }
}

class FakeSnapshotDao(
    private val store: InMemoryGardenStore,
) : SnapshotDao {
    override fun observeAll(): Flow<List<SnapshotEntity>> =
        store.snapshots.map { list ->
            list.sortedWith(compareByDescending<SnapshotEntity> { it.capturedAt }.thenByDescending { it.createdAt })
        }

    override fun observeByPlanting(plantingId: String): Flow<List<SnapshotEntity>> =
        observeAll().map { list -> list.filter { it.plantingId == plantingId } }

    override suspend fun getById(id: String): SnapshotEntity? = store.snapshots.value.firstOrNull { it.id == id }

    override suspend fun getByPlanting(plantingId: String): List<SnapshotEntity> =
        store.snapshots.value
            .filter { it.plantingId == plantingId }
            .sortedWith(compareBy<SnapshotEntity> { it.capturedAt }.thenBy { it.createdAt })

    override suspend fun getBySpace(spaceId: String): List<SnapshotEntity> {
        val plantingIds =
            store.plantings.value
                .filter { it.spaceId == spaceId }
                .map { it.id }
                .toSet()
        return store.snapshots.value.filter { it.plantingId in plantingIds }
    }

    override suspend fun countByPlanting(plantingId: String): Int =
        store.snapshots.value.count { it.plantingId == plantingId }

    override suspend fun upsert(snapshot: SnapshotEntity) {
        if (store.failNextSnapshotUpsert) {
            store.failNextSnapshotUpsert = false
            error("Simulated database write failure")
        }
        store.snapshots.update { current ->
            current.filterNot { it.id == snapshot.id } + snapshot
        }
    }

    override suspend fun clearBaselineForPlanting(plantingId: String) {
        store.snapshots.update { current ->
            current.map { entity ->
                if (entity.plantingId == plantingId) entity.copy(isBaseline = false) else entity
            }
        }
    }

    override suspend fun setBaseline(
        id: String,
        isBaseline: Boolean,
    ) {
        store.snapshots.update { current ->
            current.map { entity ->
                if (entity.id == id) entity.copy(isBaseline = isBaseline) else entity
            }
        }
    }

    override suspend fun updateNote(
        id: String,
        note: String,
    ) {
        store.snapshots.update { current ->
            current.map { entity ->
                if (entity.id == id) entity.copy(note = note) else entity
            }
        }
    }

    override suspend fun deleteById(id: String) {
        store.snapshots.update { current -> current.filterNot { it.id == id } }
    }
}

class FakePhotoStorage : PhotoStorage {
    val files = mutableMapOf<String, ByteArray>()
    val deletedPaths = mutableListOf<String>()

    override suspend fun save(
        snapshotId: String,
        imageBytes: ByteArray,
        thumbnailBytes: ByteArray?,
    ): StoredPhoto {
        val imagePath = "snapshots/$snapshotId.jpg"
        val thumbPath = "snapshots/${snapshotId}_thumb.jpg"
        files[imagePath] = imageBytes
        files[thumbPath] = thumbnailBytes ?: imageBytes
        return StoredPhoto(imagePath = imagePath, thumbnailPath = thumbPath)
    }

    override suspend fun delete(relativePaths: List<String>) {
        relativePaths.forEach { path ->
            files.remove(path)
            deletedPaths += path
        }
    }

    override fun resolvePath(relativePath: String): String = "/sandbox/$relativePath"
}

class FakeSettingsRepository(
    initial: AppSettings = AppSettings(),
) : SettingsRepository {
    private val settings = MutableStateFlow(initial)

    override fun observeSettings(): Flow<AppSettings> = settings

    override suspend fun setComfortViewEnabled(enabled: Boolean) {
        settings.update { it.copy(comfortViewEnabled = enabled) }
    }

    override suspend fun setSaveToPhotosEnabled(enabled: Boolean) {
        settings.update { it.copy(saveToPhotosEnabled = enabled) }
    }
}

data class RecordedAnalyticsEvent(
    val name: String,
    val properties: Map<String, String>,
)

class FakeAnalyticsTracker : AnalyticsTracker {
    val events = mutableListOf<RecordedAnalyticsEvent>()

    override fun track(
        eventName: String,
        properties: Map<String, String>,
    ) {
        events += RecordedAnalyticsEvent(name = eventName, properties = properties)
    }
}

class FakeAppClock(
    private var currentMillis: Long = 1_000L,
    private val stepMillis: Long = 1_000L,
) : AppClock {
    override fun nowEpochMillis(): Long {
        val value = currentMillis
        currentMillis += stepMillis
        return value
    }
}

class FakeIdGenerator : IdGenerator {
    private var counter = 0

    override fun nextId(): String {
        counter += 1
        return "id-$counter"
    }
}
