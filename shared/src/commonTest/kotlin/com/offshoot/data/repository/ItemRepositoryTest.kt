package com.offshoot.data.repository

import com.offshoot.config.AppConfig
import com.offshoot.data.network.KtorItemRemoteDataSource
import com.offshoot.data.network.createHttpClient
import com.offshoot.fakes.FakeItemDao
import io.ktor.client.engine.mock.MockEngine
import io.ktor.client.engine.mock.respond
import io.ktor.http.HttpHeaders
import io.ktor.http.HttpStatusCode
import io.ktor.http.headersOf
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.test.runTest
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

class ItemRepositoryTest {
    @Test
    fun addAndDeleteItemPersistsThroughDao() =
        runTest {
            val dao = FakeItemDao()
            val config = AppConfig(apiBaseUrl = "https://api.offshoot.test", environmentName = "Test", isDebug = true)
            val engine =
                MockEngine {
                    respond(
                        content = "[]",
                        status = HttpStatusCode.OK,
                        headers = headersOf(HttpHeaders.ContentType, "application/json"),
                    )
                }
            val repository =
                ItemRepository(
                    itemDao = dao,
                    remoteDataSource = KtorItemRemoteDataSource(createHttpClient(config, engine), config),
                    idGenerator = { "item-1" },
                )

            repository.addItem(title = "  Buy coffee  ", note = "Light roast")
            val stored = repository.observeItems().first()
            assertEquals(1, stored.size)
            assertEquals("Buy coffee", stored.first().title)
            assertEquals("Light roast", stored.first().note)

            repository.deleteItem("item-1")
            assertTrue(repository.observeItems().first().isEmpty())
        }

    @Test
    fun refreshFromRemoteDeserializesKtorPayloadIntoLocalDao() =
        runTest {
            val dao = FakeItemDao()
            val config = AppConfig(apiBaseUrl = "https://api.offshoot.test", environmentName = "Test", isDebug = false)
            val payload =
                """
                [
                  {"id":"remote-1","title":"Launch Offshoot","note":"Liquid Glass + Material 3","isCompleted":false}
                ]
                """.trimIndent()
            val engine =
                MockEngine { request ->
                    assertEquals("https://api.offshoot.test/items", request.url.toString())
                    respond(
                        content = payload,
                        status = HttpStatusCode.OK,
                        headers = headersOf(HttpHeaders.ContentType, "application/json"),
                    )
                }
            val repository =
                ItemRepository(
                    itemDao = dao,
                    remoteDataSource = KtorItemRemoteDataSource(createHttpClient(config, engine), config),
                )

            val result = repository.refreshFromRemote()
            assertEquals(1, result.getOrThrow())
            val stored = repository.observeItems().first()
            assertEquals(1, stored.size)
            assertEquals("Launch Offshoot", stored.first().title)
        }
}
