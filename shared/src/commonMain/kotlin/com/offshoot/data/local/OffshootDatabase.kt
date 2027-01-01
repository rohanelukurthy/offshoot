package com.offshoot.data.local

import androidx.room3.ConstructedBy
import androidx.room3.Dao
import androidx.room3.Database
import androidx.room3.Entity
import androidx.room3.ForeignKey
import androidx.room3.Index
import androidx.room3.Insert
import androidx.room3.OnConflictStrategy
import androidx.room3.PrimaryKey
import androidx.room3.Query
import androidx.room3.RoomDatabase
import androidx.room3.RoomDatabaseConstructor
import com.offshoot.domain.model.ArrangementStyle
import kotlinx.coroutines.flow.Flow

const val OFFSHOOT_DB_NAME = "offshoot.db"

@Entity(tableName = "spaces")
data class SpaceEntity(
    @PrimaryKey val id: String,
    val name: String,
    val createdAt: Long,
    val updatedAt: Long,
)

@Entity(
    tableName = "plantings",
    foreignKeys = [
        ForeignKey(
            entity = SpaceEntity::class,
            parentColumns = ["id"],
            childColumns = ["spaceId"],
            onDelete = ForeignKey.CASCADE,
        ),
    ],
    indices = [
        Index(value = ["spaceId"]),
    ],
)
data class PlantingEntity(
    @PrimaryKey val id: String,
    val spaceId: String,
    val name: String,
    val arrangementStyle: ArrangementStyle,
    val speciesLabel: String?,
    val createdAt: Long,
    val updatedAt: Long,
)

@Entity(
    tableName = "snapshots",
    foreignKeys = [
        ForeignKey(
            entity = PlantingEntity::class,
            parentColumns = ["id"],
            childColumns = ["plantingId"],
            onDelete = ForeignKey.CASCADE,
        ),
    ],
    indices = [
        Index(value = ["plantingId"]),
        Index(value = ["plantingId", "capturedAt"]),
    ],
)
data class SnapshotEntity(
    @PrimaryKey val id: String,
    val plantingId: String,
    val imagePath: String,
    val thumbnailPath: String,
    val note: String,
    val isBaseline: Boolean,
    val capturedAt: Long,
    val createdAt: Long,
)

@Dao
interface SpaceDao {
    @Query("SELECT * FROM spaces ORDER BY createdAt ASC, name COLLATE NOCASE ASC")
    fun observeAll(): Flow<List<SpaceEntity>>

    @Query("SELECT * FROM spaces WHERE id = :id LIMIT 1")
    suspend fun getById(id: String): SpaceEntity?

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun upsert(space: SpaceEntity)

    @Query("DELETE FROM spaces WHERE id = :id")
    suspend fun deleteById(id: String)
}

@Dao
interface PlantingDao {
    @Query("SELECT * FROM plantings ORDER BY updatedAt DESC, createdAt DESC")
    fun observeAll(): Flow<List<PlantingEntity>>

    @Query("SELECT * FROM plantings WHERE spaceId = :spaceId ORDER BY updatedAt DESC, createdAt DESC")
    fun observeBySpace(spaceId: String): Flow<List<PlantingEntity>>

    @Query("SELECT * FROM plantings WHERE id = :id LIMIT 1")
    fun observeById(id: String): Flow<PlantingEntity?>

    @Query("SELECT * FROM plantings WHERE id = :id LIMIT 1")
    suspend fun getById(id: String): PlantingEntity?

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun upsert(planting: PlantingEntity)

    @Query("DELETE FROM plantings WHERE id = :id")
    suspend fun deleteById(id: String)
}

@Dao
interface SnapshotDao {
    @Query("SELECT * FROM snapshots ORDER BY capturedAt DESC, createdAt DESC")
    fun observeAll(): Flow<List<SnapshotEntity>>

    @Query("SELECT * FROM snapshots WHERE plantingId = :plantingId ORDER BY capturedAt DESC, createdAt DESC")
    fun observeByPlanting(plantingId: String): Flow<List<SnapshotEntity>>

    @Query("SELECT * FROM snapshots WHERE id = :id LIMIT 1")
    suspend fun getById(id: String): SnapshotEntity?

    @Query("SELECT * FROM snapshots WHERE plantingId = :plantingId ORDER BY capturedAt ASC, createdAt ASC")
    suspend fun getByPlanting(plantingId: String): List<SnapshotEntity>

    @Query(
        """
        SELECT s.* FROM snapshots s
        INNER JOIN plantings p ON s.plantingId = p.id
        WHERE p.spaceId = :spaceId
        """,
    )
    suspend fun getBySpace(spaceId: String): List<SnapshotEntity>

    @Query("SELECT COUNT(*) FROM snapshots WHERE plantingId = :plantingId")
    suspend fun countByPlanting(plantingId: String): Int

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun upsert(snapshot: SnapshotEntity)

    @Query("UPDATE snapshots SET isBaseline = 0 WHERE plantingId = :plantingId")
    suspend fun clearBaselineForPlanting(plantingId: String)

    @Query("UPDATE snapshots SET isBaseline = :isBaseline WHERE id = :id")
    suspend fun setBaseline(
        id: String,
        isBaseline: Boolean,
    )

    @Query("UPDATE snapshots SET note = :note WHERE id = :id")
    suspend fun updateNote(
        id: String,
        note: String,
    )

    @Query("DELETE FROM snapshots WHERE id = :id")
    suspend fun deleteById(id: String)
}

@Database(
    entities = [
        SpaceEntity::class,
        PlantingEntity::class,
        SnapshotEntity::class,
    ],
    version = 2,
)
@ConstructedBy(OffshootDatabaseConstructor::class)
abstract class OffshootDatabase : RoomDatabase() {
    abstract fun spaceDao(): SpaceDao

    abstract fun plantingDao(): PlantingDao

    abstract fun snapshotDao(): SnapshotDao
}

// KSP generates the actual implementation for each platform target.
@Suppress("KotlinNoActualForExpect")
expect object OffshootDatabaseConstructor : RoomDatabaseConstructor<OffshootDatabase> {
    override fun initialize(): OffshootDatabase
}
