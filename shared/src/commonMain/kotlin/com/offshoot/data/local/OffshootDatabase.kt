package com.offshoot.data.local

import androidx.room3.ConstructedBy
import androidx.room3.Dao
import androidx.room3.Database
import androidx.room3.Entity
import androidx.room3.Insert
import androidx.room3.OnConflictStrategy
import androidx.room3.PrimaryKey
import androidx.room3.Query
import androidx.room3.RoomDatabase
import androidx.room3.RoomDatabaseConstructor
import kotlinx.coroutines.flow.Flow

const val OFFSHOOT_DB_NAME = "offshoot.db"

@Entity(tableName = "items")
data class ItemEntity(
    @PrimaryKey val id: String,
    val title: String,
    val note: String,
    val isCompleted: Boolean,
)

@Dao
interface ItemDao {
    @Query("SELECT * FROM items ORDER BY rowid DESC")
    fun observeAll(): Flow<List<ItemEntity>>

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun upsert(item: ItemEntity)

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun upsertAll(items: List<ItemEntity>)

    @Query("UPDATE items SET isCompleted = :isCompleted WHERE id = :id")
    suspend fun setCompleted(
        id: String,
        isCompleted: Boolean,
    )

    @Query("DELETE FROM items WHERE id = :id")
    suspend fun deleteById(id: String)
}

@Database(
    entities = [ItemEntity::class],
    version = 1,
)
@ConstructedBy(OffshootDatabaseConstructor::class)
abstract class OffshootDatabase : RoomDatabase() {
    abstract fun itemDao(): ItemDao
}

// KSP generates the actual implementation for each platform target.
@Suppress("KotlinNoActualForExpect")
expect object OffshootDatabaseConstructor : RoomDatabaseConstructor<OffshootDatabase> {
    override fun initialize(): OffshootDatabase
}
