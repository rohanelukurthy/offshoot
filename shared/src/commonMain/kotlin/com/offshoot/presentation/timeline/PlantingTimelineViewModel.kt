package com.offshoot.presentation.timeline

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.offshoot.data.repository.GardenRepository
import com.offshoot.domain.model.ArrangementStyle
import com.offshoot.domain.model.Planting
import com.offshoot.domain.model.Snapshot
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.catch
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch

data class PlantingTimelineUiState(
    val planting: Planting? = null,
    val spaceName: String? = null,
    val snapshots: List<Snapshot> = emptyList(),
    val baselineSnapshot: Snapshot? = null,
    val isLoading: Boolean = true,
    val isSavingSnapshot: Boolean = false,
    val errorMessage: String? = null,
)

class PlantingTimelineViewModel(
    private val plantingId: String,
    private val gardenRepository: GardenRepository,
) : ViewModel() {
    private val isSavingSnapshot = MutableStateFlow(false)
    private val errorMessage = MutableStateFlow<String?>(null)

    val uiState: StateFlow<PlantingTimelineUiState> =
        combine(
            gardenRepository.observePlanting(plantingId),
            gardenRepository.observeSpaces(),
            gardenRepository.observeSnapshots(plantingId),
            isSavingSnapshot,
            errorMessage,
        ) { planting, spaces, snapshots, saving, error ->
            val spaceName =
                planting?.let { current ->
                    spaces.firstOrNull { it.id == current.spaceId }?.name
                }
            PlantingTimelineUiState(
                planting = planting,
                spaceName = spaceName,
                snapshots = snapshots,
                baselineSnapshot = snapshots.firstOrNull { it.isBaseline },
                isLoading = false,
                isSavingSnapshot = saving,
                errorMessage = error,
            )
        }.catch { throwable ->
            emit(
                PlantingTimelineUiState(
                    isLoading = false,
                    errorMessage = throwable.message ?: "Unable to load timeline.",
                ),
            )
        }.stateIn(
            scope = viewModelScope,
            started = SharingStarted.WhileSubscribed(stopTimeoutMillis = 5_000),
            initialValue = PlantingTimelineUiState(),
        )

    fun captureSnapshot(
        imageBytes: ByteArray,
        note: String = "",
        capturedAt: Long? = null,
    ) {
        if (isSavingSnapshot.value) return
        viewModelScope.launch {
            isSavingSnapshot.value = true
            errorMessage.value = null
            runCatching {
                gardenRepository.addSnapshot(
                    plantingId = plantingId,
                    imageBytes = imageBytes,
                    note = note,
                    capturedAt = capturedAt,
                )
            }.onFailure { error ->
                errorMessage.value = error.message ?: "Unable to save snapshot."
            }
            isSavingSnapshot.value = false
        }
    }

    fun updateSnapshotNote(
        snapshotId: String,
        note: String,
    ) {
        viewModelScope.launch {
            runCatching {
                gardenRepository.updateSnapshotNote(snapshotId = snapshotId, note = note)
            }.onFailure { error ->
                errorMessage.value = error.message ?: "Unable to update note."
            }
        }
    }

    fun setBaseline(snapshotId: String) {
        viewModelScope.launch {
            runCatching {
                gardenRepository.setBaselineSnapshot(
                    plantingId = plantingId,
                    snapshotId = snapshotId,
                )
            }.onFailure { error ->
                errorMessage.value = error.message ?: "Unable to set baseline."
            }
        }
    }

    fun deleteSnapshot(snapshotId: String) {
        viewModelScope.launch {
            runCatching {
                gardenRepository.deleteSnapshot(snapshotId)
            }.onFailure { error ->
                errorMessage.value = error.message ?: "Unable to delete snapshot."
            }
        }
    }

    fun updatePlanting(
        spaceId: String,
        name: String,
        arrangementStyle: ArrangementStyle,
        speciesLabel: String? = null,
    ) {
        viewModelScope.launch {
            runCatching {
                gardenRepository.updatePlanting(
                    plantingId = plantingId,
                    spaceId = spaceId,
                    name = name,
                    arrangementStyle = arrangementStyle,
                    speciesLabel = speciesLabel,
                )
            }.onSuccess {
                errorMessage.value = null
            }.onFailure { error ->
                errorMessage.value = error.message ?: "Unable to update planting."
            }
        }
    }

    fun resolvePhotoPath(relativePath: String): String = gardenRepository.resolvePhotoPath(relativePath)

    fun dismissError() {
        errorMessage.value = null
    }
}
