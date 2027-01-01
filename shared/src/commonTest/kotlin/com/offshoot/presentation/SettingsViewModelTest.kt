package com.offshoot.presentation

import com.offshoot.analytics.AnalyticsEvents
import com.offshoot.config.AppConfig
import com.offshoot.fakes.FakeAnalyticsTracker
import com.offshoot.fakes.FakeSettingsRepository
import com.offshoot.presentation.settings.SettingsViewModel
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.launch
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.advanceUntilIdle
import kotlinx.coroutines.test.resetMain
import kotlinx.coroutines.test.runTest
import kotlinx.coroutines.test.setMain
import kotlin.test.AfterTest
import kotlin.test.BeforeTest
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertTrue

@OptIn(ExperimentalCoroutinesApi::class)
class SettingsViewModelTest {
    private val testDispatcher = StandardTestDispatcher()

    @BeforeTest
    fun setUp() {
        Dispatchers.setMain(testDispatcher)
    }

    @AfterTest
    fun tearDown() {
        Dispatchers.resetMain()
    }

    @Test
    fun updatesPreferencesAndTracksComfortViewToggle() =
        runTest(testDispatcher) {
            val settingsRepository = FakeSettingsRepository()
            val analytics = FakeAnalyticsTracker()
            val viewModel =
                SettingsViewModel(
                    settingsRepository = settingsRepository,
                    analyticsTracker = analytics,
                    appConfig =
                        AppConfig(
                            apiBaseUrl = "https://api.offshoot.test",
                            environmentName = "Test",
                            isDebug = true,
                        ),
                )

            val collectJob = launch { viewModel.uiState.collect {} }
            advanceUntilIdle()

            assertFalse(viewModel.uiState.value.comfortViewEnabled)
            assertFalse(viewModel.uiState.value.saveToPhotosEnabled)

            viewModel.setComfortViewEnabled(true)
            viewModel.setSaveToPhotosEnabled(true)
            advanceUntilIdle()

            assertTrue(viewModel.uiState.value.comfortViewEnabled)
            assertTrue(viewModel.uiState.value.saveToPhotosEnabled)
            assertEquals(1, analytics.events.size)
            assertEquals(AnalyticsEvents.COMFORT_VIEW_TOGGLED, analytics.events.first().name)
            assertEquals("true", analytics.events.first().properties["enabled"])

            collectJob.cancel()
        }
}
