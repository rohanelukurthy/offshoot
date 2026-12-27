package com.offshoot.di

import com.offshoot.config.AppConfig
import com.offshoot.data.local.ItemDao
import com.offshoot.data.local.SettingsRepository
import com.offshoot.fakes.FakeItemDao
import com.offshoot.fakes.FakeSettingsRepository
import com.offshoot.presentation.items.ItemsViewModel
import com.offshoot.presentation.settings.SettingsViewModel
import org.koin.core.context.startKoin
import org.koin.core.context.stopKoin
import org.koin.dsl.module
import kotlin.test.AfterTest
import kotlin.test.Test
import kotlin.test.assertNotNull

class KoinModulesTest {
    @AfterTest
    fun tearDown() {
        stopKoin()
    }

    @Test
    fun sharedModuleResolvesViewModelsWithPlatformBindings() {
        val koinApp =
            startKoin {
                allowOverride(true)
                modules(
                    module {
                        single {
                            AppConfig(
                                apiBaseUrl = "https://api.offshoot.test",
                                environmentName = "Test",
                                isDebug = true,
                            )
                        }
                        single<ItemDao> { FakeItemDao() }
                    },
                    sharedModule,
                    module {
                        single<SettingsRepository> { FakeSettingsRepository() }
                    },
                )
            }

        assertNotNull(koinApp.koin.get<ItemsViewModel>())
        assertNotNull(koinApp.koin.get<SettingsViewModel>())
    }
}
