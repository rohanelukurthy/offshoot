package com.offshoot.config

data class AppConfig(
    val apiBaseUrl: String,
    val environmentName: String,
    val isDebug: Boolean,
)
