package com.offshoot.data.local

import android.content.Context
import androidx.room3.Room
import androidx.sqlite.driver.bundled.BundledSQLiteDriver
import kotlinx.coroutines.Dispatchers

fun createAndroidDatabase(context: Context): OffshootDatabase {
    val appContext = context.applicationContext
    val dbFile = appContext.getDatabasePath(OFFSHOOT_DB_NAME)
    return Room
        .databaseBuilder<OffshootDatabase>(
            context = appContext,
            name = dbFile.absolutePath,
        ).setDriver(BundledSQLiteDriver())
        .setQueryCoroutineContext(Dispatchers.IO)
        .fallbackToDestructiveMigration(dropAllTables = true)
        .build()
}
