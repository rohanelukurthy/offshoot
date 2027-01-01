package com.offshoot.di

import com.offshoot.analytics.AnalyticsTracker
import com.offshoot.analytics.DebugAnalyticsTracker
import com.offshoot.analytics.NoOpAnalyticsTracker
import com.offshoot.config.AppConfig
import com.offshoot.data.local.PlantingDao
import com.offshoot.data.local.SettingsRepository
import com.offshoot.data.local.SnapshotDao
import com.offshoot.data.local.SpaceDao
import com.offshoot.data.repository.GardenRepository
import com.offshoot.data.storage.PhotoStorage
import com.offshoot.fakes.FakePhotoStorage
import com.offshoot.fakes.FakeSettingsRepository
import com.offshoot.fakes.InMemoryGardenStore
import com.offshoot.presentation.garden.GardenViewModel
import com.offshoot.presentation.settings.SettingsViewModel
import com.offshoot.presentation.timeline.PlantingTimelineViewModel
import org.koin.core.context.startKoin
import org.koin.core.context.stopKoin
import org.koin.core.parameter.parametersOf
import org.koin.dsl.module
import kotlin.test.AfterTest
import kotlin.test.Test
import kotlin.test.assertIs
import kotlin.test.assertNotNull

class KoinModulesTest {
    @AfterTest
    fun tearDown() {
        stopKoin()
    }

    @Test
    fun sharedModuleResolvesGardenGraphAndDebugAnalytics() {
        val store = InMemoryGardenStore()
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
                        single<SpaceDao> { store.spaceDao }
                        single<PlantingDao> { store.plantingDao }
                        single<SnapshotDao> { store.snapshotDao }
                        single<PhotoStorage> { FakePhotoStorage() }
                    },
                    sharedModule,
                    module {
                        single<SettingsRepository> { FakeSettingsRepository() }
                    },
                )
            }

        assertNotNull(koinApp.koin.get<GardenRepository>())
        assertNotNull(koinApp.koin.get<GardenViewModel>())
        assertNotNull(
            koinApp.koin.get<PlantingTimelineViewModel>(
                parameters = { parametersOf("planting-1") },
            ),
        )
        assertNotNull(koinApp.koin.get<SettingsViewModel>())
        assertIs<DebugAnalyticsTracker>(koinApp.koin.get<AnalyticsTracker>())
    }

    @Test
    fun releaseConfigBindsNoOpAnalyticsTracker() {
        val store = InMemoryGardenStore()
        val koinApp =
            startKoin {
                allowOverride(true)
                modules(
                    module {
                        single {
                            AppConfig(
                                apiBaseUrl = "https://api.offshoot.app",
                                environmentName = "Release",
                                isDebug = false,
                            )
                        }
                        single<SpaceDao> { store.spaceDao }
                        single<PlantingDao> { store.plantingDao }
                        single<SnapshotDao> { store.snapshotDao }
                        single<PhotoStorage> { FakePhotoStorage() }
                    },
                    sharedModule,
                    module {
                        single<SettingsRepository> { FakeSettingsRepository() }
                    },
                )
            }

        assertIs<NoOpAnalyticsTracker>(koinApp.koin.get<AnalyticsTracker>())
    }
}
