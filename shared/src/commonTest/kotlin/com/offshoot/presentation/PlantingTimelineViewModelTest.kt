package com.offshoot.presentation

import com.offshoot.data.repository.GardenRepository
import com.offshoot.domain.model.ArrangementStyle
import com.offshoot.fakes.FakeAnalyticsTracker
import com.offshoot.fakes.FakeAppClock
import com.offshoot.fakes.FakeIdGenerator
import com.offshoot.fakes.FakePhotoStorage
import com.offshoot.fakes.InMemoryGardenStore
import com.offshoot.presentation.timeline.PlantingTimelineViewModel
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

@OptIn(ExperimentalCoroutinesApi::class)
class PlantingTimelineViewModelTest {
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
    fun capturesSnapshotsUpdatesNotesAndSwitchesBaseline() =
        runTest(testDispatcher) {
            val store = InMemoryGardenStore()
            val repository =
                GardenRepository(
                    spaceDao = store.spaceDao,
                    plantingDao = store.plantingDao,
                    snapshotDao = store.snapshotDao,
                    photoStorage = FakePhotoStorage(),
                    analyticsTracker = FakeAnalyticsTracker(),
                    clock = FakeAppClock(),
                    idGenerator = FakeIdGenerator(),
                )
            val space = repository.createSpace("Kitchen Sill")
            val planting = repository.createPlanting(space.id, "Pothos", ArrangementStyle.POT)

            val viewModel =
                PlantingTimelineViewModel(
                    plantingId = planting.id,
                    gardenRepository = repository,
                )

            val collectJob = launch { viewModel.uiState.collect {} }
            advanceUntilIdle()

            val initialState = viewModel.uiState.value
            assertEquals("Pothos", initialState.planting?.name)
            assertEquals("Kitchen Sill", initialState.spaceName)

            viewModel.captureSnapshot(imageBytes = byteArrayOf(1, 2, 3), note = "Day 1", capturedAt = 1_000L)
            advanceUntilIdle()
            viewModel.captureSnapshot(imageBytes = byteArrayOf(4, 5, 6), note = "Week 2", capturedAt = 2_000L)
            advanceUntilIdle()

            val stateAfterCapture = viewModel.uiState.value
            assertFalse(stateAfterCapture.isSavingSnapshot)
            assertEquals(2, stateAfterCapture.snapshots.size)
            assertEquals("Week 2", stateAfterCapture.snapshots[0].note)
            assertEquals("Day 1", stateAfterCapture.snapshots[1].note)
            assertEquals(stateAfterCapture.snapshots[1].id, stateAfterCapture.baselineSnapshot?.id)

            val newestId = stateAfterCapture.snapshots[0].id
            viewModel.updateSnapshotNote(newestId, "Week 2 — new leaf!")
            viewModel.setBaseline(newestId)
            advanceUntilIdle()

            val updatedState = viewModel.uiState.value
            assertEquals("Week 2 — new leaf!", updatedState.snapshots[0].note)
            assertEquals(newestId, updatedState.baselineSnapshot?.id)

            collectJob.cancel()
        }
}
