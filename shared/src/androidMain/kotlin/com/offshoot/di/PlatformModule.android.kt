package com.offshoot.di

import com.offshoot.data.local.OffshootDatabase
import com.offshoot.data.local.createAndroidDatabase
import com.offshoot.data.local.createAndroidSettingsDataStore
import com.offshoot.data.storage.AndroidPhotoStorage
import com.offshoot.data.storage.PhotoStorage
import org.koin.core.module.Module
import org.koin.dsl.module

actual val platformModule: Module =
    module {
        single { createAndroidDatabase(context = get()) }
        single { get<OffshootDatabase>().spaceDao() }
        single { get<OffshootDatabase>().plantingDao() }
        single { get<OffshootDatabase>().snapshotDao() }
        single<PhotoStorage> { AndroidPhotoStorage(context = get()) }
        single { createAndroidSettingsDataStore(context = get()) }
    }
