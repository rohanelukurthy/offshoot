package com.offshoot.data.repository

import com.offshoot.analytics.AnalyticsEvents
import com.offshoot.domain.model.ArrangementStyle
import com.offshoot.fakes.FakeAnalyticsTracker
import com.offshoot.fakes.FakeAppClock
import com.offshoot.fakes.FakeIdGenerator
import com.offshoot.fakes.FakePhotoStorage
import com.offshoot.fakes.InMemoryGardenStore
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.test.runTest
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNull
import kotlin.test.assertTrue

class GardenRepositoryTest {
    private data class GardenFixture(
        val repository: GardenRepository,
        val photoStorage: FakePhotoStorage,
        val store: InMemoryGardenStore,
        val analytics: FakeAnalyticsTracker,
    )

    private fun createFixture(): GardenFixture {
        val store = InMemoryGardenStore()
        val photoStorage = FakePhotoStorage()
        val analytics = FakeAnalyticsTracker()
        val repository =
            GardenRepository(
                spaceDao = store.spaceDao,
                plantingDao = store.plantingDao,
                snapshotDao = store.snapshotDao,
                photoStorage = photoStorage,
                analyticsTracker = analytics,
                clock = FakeAppClock(),
                idGenerator = FakeIdGenerator(),
            )
        return GardenFixture(
            repository = repository,
            photoStorage = photoStorage,
            store = store,
            analytics = analytics,
        )
    }

    @Test
    fun createRenameAndValidateSpace() =
        runTest {
            val (repository, _, _, analytics) = createFixture()

            assertFailsWith<IllegalArgumentException> {
                repository.createSpace("   ")
            }

            val space = repository.createSpace("  Living Room  ")
            assertEquals("Living Room", space.name)
            assertEquals(listOf(AnalyticsEvents.SPACE_CREATED), analytics.events.map { it.name })

            repository.renameSpace(space.id, "Sunroom")
            val spaces = repository.observeSpaces().first()
            assertEquals(1, spaces.size)
            assertEquals("Sunroom", spaces.first().name)
        }

    @Test
    fun firstSnapshotAutoMarkedBaselineAndSummaryReflectsState() =
        runTest {
            val (repository, photoStorage, _, analytics) = createFixture()

            val space = repository.createSpace("Front Porch")
            val planting =
                repository.createPlanting(
                    spaceId = space.id,
                    name = "Hydrangea Bed",
                    arrangementStyle = ArrangementStyle.PATCH,
                    speciesLabel = "Hydrangea macrophylla",
                )

            val firstSnapshot =
                repository.addSnapshot(
                    plantingId = planting.id,
                    imageBytes = byteArrayOf(1, 2, 3),
                    note = "Spring buds",
                )
            val secondSnapshot =
                repository.addSnapshot(
                    plantingId = planting.id,
                    imageBytes = byteArrayOf(4, 5, 6),
                )

            assertTrue(firstSnapshot.isBaseline)
            assertFalse(secondSnapshot.isBaseline)
            assertEquals("/sandbox/${firstSnapshot.imagePath}", repository.resolvePhotoPath(firstSnapshot.imagePath))
            assertTrue(photoStorage.files.containsKey(firstSnapshot.imagePath))
            assertTrue(photoStorage.files.containsKey(firstSnapshot.thumbnailPath))

            val summaries = repository.observePlantingSummaries().first()
            assertEquals(1, summaries.size)
            val summary = summaries.first()
            assertEquals("Front Porch", summary.spaceName)
            assertEquals(2, summary.snapshotCount)
            assertEquals(secondSnapshot.id, summary.latestSnapshot?.id)
            assertEquals(firstSnapshot.id, summary.baselineSnapshot?.id)

            val snapshotEvents = analytics.events.filter { it.name == AnalyticsEvents.SNAPSHOT_CAPTURED }
            assertEquals(2, snapshotEvents.size)
            assertEquals("true", snapshotEvents[0].properties["is_baseline"])
            assertEquals("true", snapshotEvents[0].properties["has_note"])
            assertEquals("false", snapshotEvents[1].properties["is_baseline"])
            assertEquals("false", snapshotEvents[1].properties["has_note"])
        }

    @Test
    fun deletingBaselinePromotesOldestRemainingSnapshot() =
        runTest {
            val (repository, photoStorage) = createFixture()

            val space = repository.createSpace("Patio")
            val planting = repository.createPlanting(space.id, "Monstera", ArrangementStyle.POT)

            val snap1 = repository.addSnapshot(planting.id, byteArrayOf(1), capturedAt = 100L)
            val snap2 = repository.addSnapshot(planting.id, byteArrayOf(2), capturedAt = 200L)
            val snap3 = repository.addSnapshot(planting.id, byteArrayOf(3), capturedAt = 300L)

            assertTrue(snap1.isBaseline)
            repository.deleteSnapshot(snap1.id)

            assertFalse(photoStorage.files.containsKey(snap1.imagePath))
            assertFalse(photoStorage.files.containsKey(snap1.thumbnailPath))

            val remaining = repository.observeSnapshots(planting.id).first()
            assertEquals(2, remaining.size)
            assertEquals(snap3.id, remaining[0].id)
            assertFalse(remaining[0].isBaseline)
            assertEquals(snap2.id, remaining[1].id)
            assertTrue(remaining[1].isBaseline)
        }

    @Test
    fun setBaselineSwitchesBaselineToRequestedSnapshot() =
        runTest {
            val (repository) = createFixture()

            val space = repository.createSpace("Patio")
            val planting = repository.createPlanting(space.id, "Fern Corner", ArrangementStyle.CORNER)
            val snap1 = repository.addSnapshot(planting.id, byteArrayOf(1))
            val snap2 = repository.addSnapshot(planting.id, byteArrayOf(2))

            repository.setBaselineSnapshot(planting.id, snap2.id)

            val snapshots = repository.observeSnapshots(planting.id).first()
            val byId = snapshots.associateBy { it.id }
            assertFalse(byId.getValue(snap1.id).isBaseline)
            assertTrue(byId.getValue(snap2.id).isBaseline)
        }

    @Test
    fun deletingSpaceOrPlantingCleansUpAllSnapshotFiles() =
        runTest {
            val (repository, photoStorage) = createFixture()

            val space = repository.createSpace("Backyard")
            val pot = repository.createPlanting(space.id, "Rosemary", ArrangementStyle.POT)
            val patch = repository.createPlanting(space.id, "Lavender", ArrangementStyle.PATCH)

            val potSnap = repository.addSnapshot(pot.id, byteArrayOf(1, 2))
            val patchSnap = repository.addSnapshot(patch.id, byteArrayOf(3, 4))

            repository.deletePlanting(pot.id)
            assertFalse(photoStorage.files.containsKey(potSnap.imagePath))
            assertTrue(photoStorage.files.containsKey(patchSnap.imagePath))

            repository.deleteSpace(space.id)
            assertTrue(photoStorage.files.isEmpty())
            assertTrue(repository.observeSpaces().first().isEmpty())
            assertNull(repository.observePlanting(patch.id).first())
        }

    @Test
    fun failedDatabaseInsertCleansUpSavedPhotoFiles() =
        runTest {
            val (repository, photoStorage, store) = createFixture()

            val space = repository.createSpace("Balcony")
            val planting = repository.createPlanting(space.id, "Basil", ArrangementStyle.POT)

            store.failNextSnapshotUpsert = true
            assertFailsWith<IllegalStateException> {
                repository.addSnapshot(planting.id, byteArrayOf(9, 8, 7))
            }

            assertTrue(photoStorage.files.isEmpty())
            assertEquals(2, photoStorage.deletedPaths.size)
        }
}
