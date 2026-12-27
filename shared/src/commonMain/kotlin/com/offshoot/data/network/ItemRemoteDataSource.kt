package com.offshoot.data.network

import com.offshoot.config.AppConfig
import io.ktor.client.HttpClient
import io.ktor.client.call.body
import io.ktor.client.request.get
import kotlinx.serialization.Serializable

@Serializable
data class RemoteItemDto(
    val id: String,
    val title: String,
    val note: String = "",
    val isCompleted: Boolean = false,
)

interface ItemRemoteDataSource {
    suspend fun fetchItems(): List<RemoteItemDto>
}

class KtorItemRemoteDataSource(
    private val httpClient: HttpClient,
    private val config: AppConfig,
) : ItemRemoteDataSource {
    override suspend fun fetchItems(): List<RemoteItemDto> {
        val baseUrl = config.apiBaseUrl.trimEnd('/')
        return httpClient.get("$baseUrl/items").body()
    }
}
