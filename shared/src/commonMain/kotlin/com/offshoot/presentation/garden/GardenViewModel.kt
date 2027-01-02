package com.offshoot.presentation.garden

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.offshoot.data.repository.GardenRepository
import com.offshoot.domain.model.ArrangementStyle
import com.offshoot.domain.model.PlantingSummary
import com.offshoot.domain.model.Space
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.catch
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch

data class GardenUiState(
    val spaces: List<Space> = emptyList(),
    val selectedSpaceId: String? = null,
    val plantings: List<PlantingSummary> = emptyList(),
    val isLoading: Boolean = true,
    val errorMessage: String? = null,
)

class GardenViewModel(
    private val gardenRepository: GardenRepository,
) : ViewModel() {
    private val selectedSpaceId = MutableStateFlow<String?>(null)
    private val errorMessage = MutableStateFlow<String?>(null)

    val uiState: StateFlow<GardenUiState> =
        combine(
            gardenRepository.observeSpaces(),
            gardenRepository.observePlantingSummaries(),
            selectedSpaceId,
            errorMessage,
        ) { spaces, allPlantings, activeSpaceId, error ->
            val validSelectedSpaceId =
                activeSpaceId?.takeIf { id -> spaces.any { it.id == id } }
            val visiblePlantings =
                if (validSelectedSpaceId == null) {
                    allPlantings
                } else {
                    allPlantings.filter { it.planting.spaceId == validSelectedSpaceId }
                }
            GardenUiState(
                spaces = spaces,
                selectedSpaceId = validSelectedSpaceId,
                plantings = visiblePlantings,
                isLoading = false,
                errorMessage = error,
            )
        }.catch { throwable ->
            emit(
                GardenUiState(
                    isLoading = false,
                    errorMessage = throwable.message ?: "Unable to load your garden.",
                ),
            )
        }.stateIn(
            scope = viewModelScope,
            started = SharingStarted.WhileSubscribed(stopTimeoutMillis = 5_000),
            initialValue = GardenUiState(),
        )

    fun selectSpace(spaceId: String?) {
        selectedSpaceId.value = spaceId
    }

    fun createSpace(name: String) {
        viewModelScope.launch {
            runCatching {
                gardenRepository.createSpace(name)
            }.onSuccess {
                errorMessage.value = null
            }.onFailure { error ->
                errorMessage.value = error.message ?: "Unable to create space."
            }
        }
    }

    fun renameSpace(
        spaceId: String,
        name: String,
    ) {
        viewModelScope.launch {
            runCatching {
                gardenRepository.renameSpace(spaceId = spaceId, name = name)
            }.onSuccess {
                errorMessage.value = null
            }.onFailure { error ->
                errorMessage.value = error.message ?: "Unable to rename space."
            }
        }
    }

    fun deleteSpace(spaceId: String) {
        viewModelScope.launch {
            runCatching {
                gardenRepository.deleteSpace(spaceId)
            }.onSuccess {
                if (selectedSpaceId.value == spaceId) {
                    selectedSpaceId.value = null
                }
                errorMessage.value = null
            }.onFailure { error ->
                errorMessage.value = error.message ?: "Unable to delete space."
            }
        }
    }

    fun createPlanting(
        spaceId: String,
        name: String,
        arrangementStyle: ArrangementStyle,
        speciesLabel: String? = null,
    ) {
        viewModelScope.launch {
            runCatching {
                gardenRepository.createPlanting(
                    spaceId = spaceId,
                    name = name,
                    arrangementStyle = arrangementStyle,
                    speciesLabel = speciesLabel,
                )
            }.onSuccess {
                errorMessage.value = null
            }.onFailure { error ->
                errorMessage.value = error.message ?: "Unable to add planting."
            }
        }
    }

    fun createSpaceAndPlanting(
        spaceName: String,
        plantingName: String,
        arrangementStyle: ArrangementStyle,
        speciesLabel: String? = null,
    ) {
        viewModelScope.launch {
            runCatching {
                val space = gardenRepository.createSpace(spaceName)
                gardenRepository.createPlanting(
                    spaceId = space.id,
                    name = plantingName,
                    arrangementStyle = arrangementStyle,
                    speciesLabel = speciesLabel,
                )
            }.onSuccess {
                errorMessage.value = null
            }.onFailure { error ->
                errorMessage.value = error.message ?: "Unable to add planting."
            }
        }
    }

    fun deletePlanting(plantingId: String) {
        viewModelScope.launch {
            runCatching {
                gardenRepository.deletePlanting(plantingId)
            }.onSuccess {
                errorMessage.value = null
            }.onFailure { error ->
                errorMessage.value = error.message ?: "Unable to delete planting."
            }
        }
    }

    fun resolvePhotoPath(relativePath: String): String = gardenRepository.resolvePhotoPath(relativePath)

    fun dismissError() {
        errorMessage.value = null
    }
}
