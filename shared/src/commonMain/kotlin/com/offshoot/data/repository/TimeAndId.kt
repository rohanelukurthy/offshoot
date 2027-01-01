package com.offshoot.data.repository

import kotlin.time.Clock
import kotlin.time.ExperimentalTime
import kotlin.uuid.ExperimentalUuidApi
import kotlin.uuid.Uuid

interface AppClock {
    fun nowEpochMillis(): Long
}

class SystemAppClock : AppClock {
    @OptIn(ExperimentalTime::class)
    override fun nowEpochMillis(): Long = Clock.System.now().toEpochMilliseconds()
}

interface IdGenerator {
    fun nextId(): String
}

class UuidGenerator : IdGenerator {
    @OptIn(ExperimentalUuidApi::class)
    override fun nextId(): String = Uuid.random().toString()
}
