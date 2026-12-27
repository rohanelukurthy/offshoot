package com.offshoot.data.repository

import com.offshoot.data.local.ItemDao
import com.offshoot.data.local.ItemEntity
import com.offshoot.data.network.ItemRemoteDataSource
import com.offshoot.data.network.RemoteItemDto
import com.offshoot.domain.model.Item
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map
import kotlin.uuid.ExperimentalUuidApi
import kotlin.uuid.Uuid

class ItemRepository(
    private val itemDao: ItemDao,
    private val remoteDataSource: ItemRemoteDataSource,
    private val idGenerator: () -> String = { generateId() },
) {
    fun observeItems(): Flow<List<Item>> =
        itemDao.observeAll().map { entities ->
            entities.map { it.toDomain() }
        }

    suspend fun addItem(
        title: String,
        note: String = "",
    ): Item {
        val trimmedTitle = title.trim()
        require(trimmedTitle.isNotEmpty()) { "Item title cannot be blank." }
        val entity =
            ItemEntity(
                id = idGenerator(),
                title = trimmedTitle,
                note = note.trim(),
                isCompleted = false,
            )
        itemDao.upsert(entity)
        return entity.toDomain()
    }

    suspend fun setCompleted(
        id: String,
        isCompleted: Boolean,
    ) {
        itemDao.setCompleted(id = id, isCompleted = isCompleted)
    }

    suspend fun deleteItem(id: String) {
        itemDao.deleteById(id)
    }

    suspend fun refreshFromRemote(): Result<Int> =
        runCatching {
            val remoteItems = remoteDataSource.fetchItems()
            itemDao.upsertAll(remoteItems.map { it.toEntity() })
            remoteItems.size
        }
}

private fun ItemEntity.toDomain(): Item =
    Item(
        id = id,
        title = title,
        note = note,
        isCompleted = isCompleted,
    )

private fun RemoteItemDto.toEntity(): ItemEntity =
    ItemEntity(
        id = id,
        title = title,
        note = note,
        isCompleted = isCompleted,
    )

@OptIn(ExperimentalUuidApi::class)
private fun generateId(): String = Uuid.random().toString()
