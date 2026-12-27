package com.offshoot.presentation

import com.offshoot.data.repository.ItemRepository
import com.offshoot.fakes.FakeItemDao
import com.offshoot.fakes.FakeItemRemoteDataSource
import com.offshoot.fakes.FakeSettingsRepository
import com.offshoot.presentation.items.ItemsViewModel
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.flow.collect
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
import kotlin.test.assertTrue

@OptIn(ExperimentalCoroutinesApi::class)
class ItemsViewModelTest {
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
    fun completedItemsRespectSettingsFilter() =
        runTest(testDispatcher) {
            val dao = FakeItemDao()
            val settingsRepo = FakeSettingsRepository()
            val remote = FakeItemRemoteDataSource()
            var counter = 0
            val repo = ItemRepository(dao, remote, idGenerator = { "id-${++counter}" })
            val viewModel = ItemsViewModel(repo, settingsRepo)

            val collectJob = launch { viewModel.uiState.collect() }

            viewModel.addItem("First item")
            advanceUntilIdle()
            val addedItems = viewModel.uiState.value.items
            assertEquals(1, addedItems.size)

            viewModel.toggleCompleted(addedItems.first())
            advanceUntilIdle()
            val updatedItems = viewModel.uiState.value.items
            assertTrue(updatedItems.first().isCompleted)

            settingsRepo.setShowCompletedItems(false)
            advanceUntilIdle()
            val filteredItems = viewModel.uiState.value.items
            assertTrue(filteredItems.isEmpty())

            collectJob.cancel()
        }
}
