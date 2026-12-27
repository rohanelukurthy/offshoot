package com.offshoot.data.local

import android.content.Context
import androidx.datastore.core.DataStore
import androidx.datastore.preferences.core.Preferences

fun createAndroidSettingsDataStore(context: Context): DataStore<Preferences> {
    val appContext = context.applicationContext
    return createSettingsDataStore {
        appContext.filesDir.resolve(SETTINGS_DATASTORE_FILE).absolutePath
    }
}
