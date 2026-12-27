package com.offshoot.android

import android.app.Application
import com.offshoot.config.AppConfig
import com.offshoot.di.initKoin
import org.koin.android.ext.koin.androidContext

class OffshootApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        initKoin(
            config =
                AppConfig(
                    apiBaseUrl = BuildConfig.API_BASE_URL,
                    environmentName = BuildConfig.ENVIRONMENT_NAME,
                    isDebug = BuildConfig.DEBUG,
                ),
        ) {
            androidContext(this@OffshootApplication)
        }
    }
}
