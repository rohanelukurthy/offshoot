package com.offshoot.data.local

import androidx.datastore.core.DataStore
import androidx.datastore.preferences.core.PreferenceDataStoreFactory
import androidx.datastore.preferences.core.Preferences
import androidx.datastore.preferences.core.booleanPreferencesKey
import androidx.datastore.preferences.core.edit
import com.offshoot.domain.model.AppSettings
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map
import okio.Path.Companion.toPath

const val SETTINGS_DATASTORE_FILE = "offshoot_settings.preferences_pb"

interface SettingsRepository {
    fun observeSettings(): Flow<AppSettings>

    suspend fun setShowCompletedItems(enabled: Boolean)
}

class DataStoreSettingsRepository(
    private val dataStore: DataStore<Preferences>,
) : SettingsRepository {
    override fun observeSettings(): Flow<AppSettings> =
        dataStore.data.map { prefs ->
            AppSettings(
                showCompletedItems = prefs[KEY_SHOW_COMPLETED] ?: true,
            )
        }

    override suspend fun setShowCompletedItems(enabled: Boolean) {
        dataStore.edit { prefs ->
            prefs[KEY_SHOW_COMPLETED] = enabled
        }
    }

    private companion object {
        val KEY_SHOW_COMPLETED = booleanPreferencesKey("show_completed_items")
    }
}

fun createSettingsDataStore(producePath: () -> String): DataStore<Preferences> =
    PreferenceDataStoreFactory.createWithPath(
        produceFile = { producePath().toPath() },
    )
