package com.offshoot.di

import com.offshoot.config.AppConfig
import com.offshoot.presentation.items.ItemsViewModel
import com.offshoot.presentation.settings.SettingsViewModel
import org.koin.core.component.KoinComponent
import org.koin.core.component.get

object KoinHelper : KoinComponent {
    fun start(config: AppConfig) {
        initKoin(config = config)
    }

    fun itemsViewModel(): ItemsViewModel = get()

    fun settingsViewModel(): SettingsViewModel = get()
}
