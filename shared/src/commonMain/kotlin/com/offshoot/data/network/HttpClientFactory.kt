package com.offshoot.data.network

import com.offshoot.config.AppConfig
import io.ktor.client.HttpClient
import io.ktor.client.engine.HttpClientEngine
import io.ktor.client.plugins.contentnegotiation.ContentNegotiation
import io.ktor.client.plugins.logging.LogLevel
import io.ktor.client.plugins.logging.Logging
import io.ktor.serialization.kotlinx.json.json
import kotlinx.serialization.json.Json

fun createAppJson(): Json =
    Json {
        ignoreUnknownKeys = true
        explicitNulls = false
        isLenient = true
    }

fun createHttpClient(
    config: AppConfig,
    engine: HttpClientEngine? = null,
): HttpClient {
    val json = createAppJson()
    return if (engine != null) {
        HttpClient(engine) {
            installDefaults(config, json)
        }
    } else {
        HttpClient {
            installDefaults(config, json)
        }
    }
}

private fun io.ktor.client.HttpClientConfig<*>.installDefaults(
    config: AppConfig,
    json: Json,
) {
    install(ContentNegotiation) {
        json(json)
    }
    if (config.isDebug) {
        install(Logging) {
            level = LogLevel.INFO
        }
    }
}
