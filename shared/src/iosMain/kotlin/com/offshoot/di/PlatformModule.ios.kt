package com.offshoot.di

import com.offshoot.data.local.OffshootDatabase
import com.offshoot.data.local.createIosDatabase
import com.offshoot.data.local.createIosSettingsDataStore
import org.koin.core.module.Module
import org.koin.dsl.module

actual val platformModule: Module =
    module {
        single { createIosDatabase() }
        single { get<OffshootDatabase>().itemDao() }
        single { createIosSettingsDataStore() }
    }
