package com.offshoot.presentation.settings

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.offshoot.config.AppConfig
import com.offshoot.data.local.SettingsRepository
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch

data class SettingsUiState(
    val showCompletedItems: Boolean = true,
    val environmentName: String = "",
    val apiBaseUrl: String = "",
    val isDebug: Boolean = false,
)

class SettingsViewModel(
    private val settingsRepository: SettingsRepository,
    private val appConfig: AppConfig,
) : ViewModel() {
    val uiState: StateFlow<SettingsUiState> =
        settingsRepository
            .observeSettings()
            .map { settings ->
                SettingsUiState(
                    showCompletedItems = settings.showCompletedItems,
                    environmentName = appConfig.environmentName,
                    apiBaseUrl = appConfig.apiBaseUrl,
                    isDebug = appConfig.isDebug,
                )
            }.stateIn(
                scope = viewModelScope,
                started = SharingStarted.WhileSubscribed(stopTimeoutMillis = 5_000),
                initialValue =
                    SettingsUiState(
                        environmentName = appConfig.environmentName,
                        apiBaseUrl = appConfig.apiBaseUrl,
                        isDebug = appConfig.isDebug,
                    ),
            )

    fun setShowCompletedItems(enabled: Boolean) {
        viewModelScope.launch {
            settingsRepository.setShowCompletedItems(enabled)
        }
    }
}
