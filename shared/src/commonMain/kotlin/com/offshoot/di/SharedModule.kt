package com.offshoot.di

import com.offshoot.analytics.AnalyticsTracker
import com.offshoot.analytics.DebugAnalyticsTracker
import com.offshoot.analytics.NoOpAnalyticsTracker
import com.offshoot.config.AppConfig
import com.offshoot.data.local.DataStoreSettingsRepository
import com.offshoot.data.local.SettingsRepository
import com.offshoot.data.network.createHttpClient
import com.offshoot.data.repository.AppClock
import com.offshoot.data.repository.GardenRepository
import com.offshoot.data.repository.IdGenerator
import com.offshoot.data.repository.SystemAppClock
import com.offshoot.data.repository.UuidGenerator
import com.offshoot.presentation.garden.GardenViewModel
import com.offshoot.presentation.settings.SettingsViewModel
import com.offshoot.presentation.timeline.PlantingTimelineViewModel
import org.koin.core.KoinApplication
import org.koin.core.context.startKoin
import org.koin.core.module.Module
import org.koin.core.module.dsl.viewModel
import org.koin.core.module.dsl.viewModelOf
import org.koin.dsl.KoinAppDeclaration
import org.koin.dsl.module

expect val platformModule: Module

val sharedModule: Module =
    module {
        single { createHttpClient(config = get()) }
        single<AnalyticsTracker> {
            val config: AppConfig = get()
            if (config.isDebug) DebugAnalyticsTracker() else NoOpAnalyticsTracker()
        }
        single<AppClock> { SystemAppClock() }
        single<IdGenerator> { UuidGenerator() }
        single {
            GardenRepository(
                spaceDao = get(),
                plantingDao = get(),
                snapshotDao = get(),
                photoStorage = get(),
                analyticsTracker = get(),
                clock = get(),
                idGenerator = get(),
            )
        }
        single<SettingsRepository> {
            DataStoreSettingsRepository(dataStore = get())
        }
        viewModelOf(::GardenViewModel)
        viewModel { params ->
            PlantingTimelineViewModel(
                plantingId = params.get(),
                gardenRepository = get(),
            )
        }
        viewModelOf(::SettingsViewModel)
    }

fun initKoin(
    config: AppConfig,
    appDeclaration: KoinAppDeclaration = {},
): KoinApplication =
    startKoin {
        appDeclaration()
        modules(
            module { single { config } },
            platformModule,
            sharedModule,
        )
    }
