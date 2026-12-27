package com.offshoot.di

import com.offshoot.data.local.OffshootDatabase
import com.offshoot.data.local.createAndroidDatabase
import com.offshoot.data.local.createAndroidSettingsDataStore
import org.koin.core.module.Module
import org.koin.dsl.module

actual val platformModule: Module =
    module {
        single { createAndroidDatabase(context = get()) }
        single { get<OffshootDatabase>().itemDao() }
        single { createAndroidSettingsDataStore(context = get()) }
    }
