package com.offshoot.presentation.items

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.offshoot.data.local.SettingsRepository
import com.offshoot.data.repository.ItemRepository
import com.offshoot.domain.model.Item
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch

data class ItemsUiState(
    val items: List<Item> = emptyList(),
    val isRefreshing: Boolean = false,
    val statusMessage: String? = null,
)

class ItemsViewModel(
    private val itemRepository: ItemRepository,
    settingsRepository: SettingsRepository,
) : ViewModel() {
    private val isRefreshing = MutableStateFlow(false)
    private val statusMessage = MutableStateFlow<String?>(null)

    val uiState: StateFlow<ItemsUiState> =
        combine(
            itemRepository.observeItems(),
            settingsRepository.observeSettings(),
            isRefreshing,
            statusMessage,
        ) { items, settings, refreshing, message ->
            val visibleItems =
                if (settings.showCompletedItems) {
                    items
                } else {
                    items.filterNot { it.isCompleted }
                }
            ItemsUiState(
                items = visibleItems,
                isRefreshing = refreshing,
                statusMessage = message,
            )
        }.stateIn(
            scope = viewModelScope,
            started = SharingStarted.WhileSubscribed(stopTimeoutMillis = 5_000),
            initialValue = ItemsUiState(),
        )

    fun addItem(
        title: String,
        note: String = "",
    ) {
        if (title.isBlank()) return
        viewModelScope.launch {
            itemRepository.addItem(title = title, note = note)
            statusMessage.value = null
        }
    }

    fun toggleCompleted(item: Item) {
        viewModelScope.launch {
            itemRepository.setCompleted(id = item.id, isCompleted = !item.isCompleted)
        }
    }

    fun deleteItem(id: String) {
        viewModelScope.launch {
            itemRepository.deleteItem(id)
        }
    }

    fun refresh() {
        if (isRefreshing.value) return
        viewModelScope.launch {
            isRefreshing.value = true
            statusMessage.value = null
            itemRepository
                .refreshFromRemote()
                .onSuccess { count ->
                    statusMessage.value = "Synced $count item(s) from server."
                }.onFailure { error ->
                    statusMessage.value =
                        "Offline mode: showing local Room items (${error.message ?: "remote unreachable"})."
                }
            isRefreshing.value = false
        }
    }

    fun dismissStatusMessage() {
        statusMessage.value = null
    }
}
