package com.offshoot.domain.model

enum class ArrangementStyle {
    POT,
    PATCH,
    CORNER,
}

data class Space(
    val id: String,
    val name: String,
    val createdAt: Long,
    val updatedAt: Long,
)

data class Planting(
    val id: String,
    val spaceId: String,
    val name: String,
    val arrangementStyle: ArrangementStyle,
    val speciesLabel: String? = null,
    val createdAt: Long,
    val updatedAt: Long,
)

data class Snapshot(
    val id: String,
    val plantingId: String,
    val imagePath: String,
    val thumbnailPath: String,
    val note: String = "",
    val isBaseline: Boolean = false,
    val capturedAt: Long,
    val createdAt: Long,
)

data class PlantingSummary(
    val planting: Planting,
    val spaceName: String,
    val latestSnapshot: Snapshot? = null,
    val baselineSnapshot: Snapshot? = null,
    val snapshotCount: Int = 0,
)
