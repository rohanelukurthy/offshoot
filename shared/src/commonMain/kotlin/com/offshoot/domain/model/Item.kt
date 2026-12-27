package com.offshoot.domain.model

data class Item(
    val id: String,
    val title: String,
    val note: String,
    val isCompleted: Boolean,
)
