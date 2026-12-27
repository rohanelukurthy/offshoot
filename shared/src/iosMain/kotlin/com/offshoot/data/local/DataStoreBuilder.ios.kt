package com.offshoot.data.local

import androidx.datastore.core.DataStore
import androidx.datastore.preferences.core.Preferences

fun createIosSettingsDataStore(): DataStore<Preferences> =
    createSettingsDataStore {
        "${iosDocumentDirectory()}/$SETTINGS_DATASTORE_FILE"
    }
