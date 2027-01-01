package com.offshoot.analytics

import com.offshoot.domain.model.ArrangementStyle

interface AnalyticsTracker {
    fun track(
        eventName: String,
        properties: Map<String, String> = emptyMap(),
    )
}

object AnalyticsEvents {
    const val SPACE_CREATED = "space_created"
    const val PLANTING_CREATED = "planting_created"
    const val SNAPSHOT_CAPTURED = "snapshot_captured"
    const val COMFORT_VIEW_TOGGLED = "comfort_view_toggled"
}

fun AnalyticsTracker.trackSpaceCreated() {
    track(eventName = AnalyticsEvents.SPACE_CREATED)
}

fun AnalyticsTracker.trackPlantingCreated(arrangementStyle: ArrangementStyle) {
    track(
        eventName = AnalyticsEvents.PLANTING_CREATED,
        properties = mapOf("arrangement_style" to arrangementStyle.name.lowercase()),
    )
}

fun AnalyticsTracker.trackSnapshotCaptured(
    isBaseline: Boolean,
    hasNote: Boolean,
) {
    track(
        eventName = AnalyticsEvents.SNAPSHOT_CAPTURED,
        properties =
            mapOf(
                "is_baseline" to isBaseline.toString(),
                "has_note" to hasNote.toString(),
            ),
    )
}

fun AnalyticsTracker.trackComfortViewToggled(enabled: Boolean) {
    track(
        eventName = AnalyticsEvents.COMFORT_VIEW_TOGGLED,
        properties = mapOf("enabled" to enabled.toString()),
    )
}

class NoOpAnalyticsTracker : AnalyticsTracker {
    override fun track(
        eventName: String,
        properties: Map<String, String>,
    ) = Unit
}

class DebugAnalyticsTracker : AnalyticsTracker {
    override fun track(
        eventName: String,
        properties: Map<String, String>,
    ) {
        val props = if (properties.isEmpty()) "" else " $properties"
        println("[Offshoot Analytics] $eventName$props")
    }
}
