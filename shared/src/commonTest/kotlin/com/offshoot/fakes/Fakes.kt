package com.offshoot.fakes

import com.offshoot.data.local.ItemDao
import com.offshoot.data.local.ItemEntity
import com.offshoot.data.local.SettingsRepository
import com.offshoot.data.network.ItemRemoteDataSource
import com.offshoot.data.network.RemoteItemDto
import com.offshoot.domain.model.AppSettings
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.update

class FakeItemDao(
    initialItems: List<ItemEntity> = emptyList(),
) : ItemDao {
    private val items = MutableStateFlow(initialItems)

    override fun observeAll(): Flow<List<ItemEntity>> = items

    override suspend fun upsert(item: ItemEntity) {
        items.update { current ->
            listOf(item) + current.filterNot { it.id == item.id }
        }
    }

    override suspend fun upsertAll(items: List<ItemEntity>) {
        this.items.update { current ->
            val incomingIds = items.map { it.id }.toSet()
            items + current.filterNot { it.id in incomingIds }
        }
    }

    override suspend fun setCompleted(
        id: String,
        isCompleted: Boolean,
    ) {
        items.update { current ->
            current.map { item ->
                if (item.id == id) item.copy(isCompleted = isCompleted) else item
            }
        }
    }

    override suspend fun deleteById(id: String) {
        items.update { current ->
            current.filterNot { it.id == id }
        }
    }
}

class FakeSettingsRepository(
    initial: AppSettings = AppSettings(),
) : SettingsRepository {
    private val settings = MutableStateFlow(initial)

    override fun observeSettings(): Flow<AppSettings> = settings

    override suspend fun setShowCompletedItems(enabled: Boolean) {
        settings.update { it.copy(showCompletedItems = enabled) }
    }
}

class FakeItemRemoteDataSource(
    var result: Result<List<RemoteItemDto>> = Result.success(emptyList()),
) : ItemRemoteDataSource {
    override suspend fun fetchItems(): List<RemoteItemDto> = result.getOrThrow()
}
