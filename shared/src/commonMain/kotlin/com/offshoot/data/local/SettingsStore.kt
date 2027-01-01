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

    suspend fun setComfortViewEnabled(enabled: Boolean)

    suspend fun setSaveToPhotosEnabled(enabled: Boolean)
}

class DataStoreSettingsRepository(
    private val dataStore: DataStore<Preferences>,
) : SettingsRepository {
    override fun observeSettings(): Flow<AppSettings> =
        dataStore.data.map { prefs ->
            AppSettings(
                comfortViewEnabled = prefs[KEY_COMFORT_VIEW_ENABLED] ?: false,
                saveToPhotosEnabled = prefs[KEY_SAVE_TO_PHOTOS_ENABLED] ?: false,
            )
        }

    override suspend fun setComfortViewEnabled(enabled: Boolean) {
        dataStore.edit { prefs ->
            prefs[KEY_COMFORT_VIEW_ENABLED] = enabled
        }
    }

    override suspend fun setSaveToPhotosEnabled(enabled: Boolean) {
        dataStore.edit { prefs ->
            prefs[KEY_SAVE_TO_PHOTOS_ENABLED] = enabled
        }
    }

    private companion object {
        val KEY_COMFORT_VIEW_ENABLED = booleanPreferencesKey("comfort_view_enabled")
        val KEY_SAVE_TO_PHOTOS_ENABLED = booleanPreferencesKey("save_to_photos_enabled")
    }
}

fun createSettingsDataStore(producePath: () -> String): DataStore<Preferences> =
    PreferenceDataStoreFactory.createWithPath(
        produceFile = { producePath().toPath() },
    )
