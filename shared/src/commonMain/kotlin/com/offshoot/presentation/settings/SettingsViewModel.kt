package com.offshoot.presentation.settings

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.offshoot.analytics.AnalyticsTracker
import com.offshoot.analytics.trackComfortViewToggled
import com.offshoot.config.AppConfig
import com.offshoot.data.local.SettingsRepository
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch

data class SettingsUiState(
    val comfortViewEnabled: Boolean = false,
    val saveToPhotosEnabled: Boolean = false,
    val environmentName: String = "",
    val apiBaseUrl: String = "",
    val isDebug: Boolean = false,
)

class SettingsViewModel(
    private val settingsRepository: SettingsRepository,
    private val analyticsTracker: AnalyticsTracker,
    private val appConfig: AppConfig,
) : ViewModel() {
    val uiState: StateFlow<SettingsUiState> =
        settingsRepository
            .observeSettings()
            .map { settings ->
                SettingsUiState(
                    comfortViewEnabled = settings.comfortViewEnabled,
                    saveToPhotosEnabled = settings.saveToPhotosEnabled,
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

    fun setComfortViewEnabled(enabled: Boolean) {
        viewModelScope.launch {
            settingsRepository.setComfortViewEnabled(enabled)
            analyticsTracker.trackComfortViewToggled(enabled)
        }
    }

    fun setSaveToPhotosEnabled(enabled: Boolean) {
        viewModelScope.launch {
            settingsRepository.setSaveToPhotosEnabled(enabled)
        }
    }
}
