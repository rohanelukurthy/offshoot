package com.offshoot.di

import com.offshoot.config.AppConfig
import com.offshoot.data.local.DataStoreSettingsRepository
import com.offshoot.data.local.SettingsRepository
import com.offshoot.data.network.ItemRemoteDataSource
import com.offshoot.data.network.KtorItemRemoteDataSource
import com.offshoot.data.network.createHttpClient
import com.offshoot.data.repository.ItemRepository
import com.offshoot.presentation.items.ItemsViewModel
import com.offshoot.presentation.settings.SettingsViewModel
import org.koin.core.KoinApplication
import org.koin.core.context.startKoin
import org.koin.core.module.Module
import org.koin.core.module.dsl.viewModelOf
import org.koin.dsl.KoinAppDeclaration
import org.koin.dsl.module

expect val platformModule: Module

val sharedModule: Module =
    module {
        single { createHttpClient(config = get()) }
        single<ItemRemoteDataSource> {
            KtorItemRemoteDataSource(httpClient = get(), config = get())
        }
        single {
            ItemRepository(itemDao = get(), remoteDataSource = get())
        }
        single<SettingsRepository> {
            DataStoreSettingsRepository(dataStore = get())
        }
        viewModelOf(::ItemsViewModel)
        viewModelOf(::SettingsViewModel)
    }

fun initKoin(
    config: AppConfig,
    appDeclaration: KoinAppDeclaration = {},
): KoinApplication =
    startKoin {
        appDeclaration()
        modules(
            module { single { config } },
            platformModule,
            sharedModule,
        )
    }
