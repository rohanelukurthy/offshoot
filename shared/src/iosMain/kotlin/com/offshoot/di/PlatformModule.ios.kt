package com.offshoot.di

import com.offshoot.data.local.OffshootDatabase
import com.offshoot.data.local.createIosDatabase
import com.offshoot.data.local.createIosSettingsDataStore
import com.offshoot.data.storage.IosPhotoStorage
import com.offshoot.data.storage.PhotoStorage
import org.koin.core.module.Module
import org.koin.dsl.module

actual val platformModule: Module =
    module {
        single { createIosDatabase() }
        single { get<OffshootDatabase>().spaceDao() }
        single { get<OffshootDatabase>().plantingDao() }
        single { get<OffshootDatabase>().snapshotDao() }
        single<PhotoStorage> { IosPhotoStorage() }
        single { createIosSettingsDataStore() }
    }
