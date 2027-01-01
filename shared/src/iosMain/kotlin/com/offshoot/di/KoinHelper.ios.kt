package com.offshoot.di

import com.offshoot.config.AppConfig
import com.offshoot.presentation.garden.GardenViewModel
import com.offshoot.presentation.settings.SettingsViewModel
import com.offshoot.presentation.timeline.PlantingTimelineViewModel
import org.koin.core.component.KoinComponent
import org.koin.core.component.get
import org.koin.core.parameter.parametersOf

object KoinHelper : KoinComponent {
    fun start(config: AppConfig) {
        initKoin(config = config)
    }

    fun gardenViewModel(): GardenViewModel = get()

    fun plantingTimelineViewModel(plantingId: String): PlantingTimelineViewModel =
        get(parameters = { parametersOf(plantingId) })

    fun settingsViewModel(): SettingsViewModel = get()
}
