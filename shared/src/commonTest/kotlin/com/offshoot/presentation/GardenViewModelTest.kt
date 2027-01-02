package com.offshoot.presentation

import com.offshoot.data.repository.GardenRepository
import com.offshoot.domain.model.ArrangementStyle
import com.offshoot.fakes.FakeAnalyticsTracker
import com.offshoot.fakes.FakeAppClock
import com.offshoot.fakes.FakeIdGenerator
import com.offshoot.fakes.FakePhotoStorage
import com.offshoot.fakes.InMemoryGardenStore
import com.offshoot.presentation.garden.GardenViewModel
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.flow.first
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
import kotlin.test.assertNotNull
import kotlin.test.assertNull

@OptIn(ExperimentalCoroutinesApi::class)
class GardenViewModelTest {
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
    fun filtersPlantingsBySelectedSpaceAndClearsSelectionOnDelete() =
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
            val viewModel = GardenViewModel(repository)

            val collectJob = launch { viewModel.uiState.collect {} }
            advanceUntilIdle()

            viewModel.createSpace("Living Room")
            viewModel.createSpace("Porch")
            advanceUntilIdle()

            val spaces = viewModel.uiState.first { it.spaces.size == 2 }.spaces
            val livingRoom = spaces[0]
            val porch = spaces[1]

            viewModel.createPlanting(livingRoom.id, "Fiddle Leaf Fig", ArrangementStyle.POT)
            viewModel.createPlanting(porch.id, "Front Flower Bed", ArrangementStyle.PATCH)
            advanceUntilIdle()

            assertFalse(viewModel.uiState.value.isLoading)
            assertEquals(2, viewModel.uiState.value.plantings.size)

            viewModel.selectSpace(livingRoom.id)
            advanceUntilIdle()
            val filteredState = viewModel.uiState.value
            val filteredPlanting = filteredState.plantings.first().planting
            assertEquals(livingRoom.id, filteredState.selectedSpaceId)
            assertEquals(1, filteredState.plantings.size)
            assertEquals("Fiddle Leaf Fig", filteredPlanting.name)

            viewModel.deleteSpace(livingRoom.id)
            advanceUntilIdle()
            val afterDeleteState = viewModel.uiState.value
            val remainingPlanting = afterDeleteState.plantings.first().planting
            assertNull(afterDeleteState.selectedSpaceId)
            assertEquals(1, afterDeleteState.plantings.size)
            assertEquals("Front Flower Bed", remainingPlanting.name)

            collectJob.cancel()
        }

    @Test
    fun blankSpaceNameSetsAndDismissesErrorMessage() =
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
            val viewModel = GardenViewModel(repository)

            val collectJob = launch { viewModel.uiState.collect {} }
            advanceUntilIdle()

            viewModel.createSpace("   ")
            advanceUntilIdle()
            assertNotNull(viewModel.uiState.value.errorMessage)

            viewModel.dismissError()
            advanceUntilIdle()
            assertNull(viewModel.uiState.value.errorMessage)

            collectJob.cancel()
        }

    @Test
    fun createsSpaceAndPlantingAtomicallyForFirstTimeOnboarding() =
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
            val viewModel = GardenViewModel(repository)

            val collectJob = launch { viewModel.uiState.collect {} }
            advanceUntilIdle()

            viewModel.createSpaceAndPlanting(
                spaceName = "Sunroom",
                plantingName = "Desk Monstera",
                arrangementStyle = ArrangementStyle.POT,
                speciesLabel = "Monstera deliciosa",
            )
            advanceUntilIdle()

            val state = viewModel.uiState.value
            val createdPlanting = state.plantings.first().planting
            assertEquals(1, state.spaces.size)
            assertEquals("Sunroom", state.spaces.first().name)
            assertEquals(1, state.plantings.size)
            assertEquals("Desk Monstera", createdPlanting.name)

            collectJob.cancel()
        }
}
