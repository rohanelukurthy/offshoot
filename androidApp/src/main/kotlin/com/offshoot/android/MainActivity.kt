package com.offshoot.android

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import com.offshoot.android.ui.OffshootApp
import com.offshoot.android.ui.theme.OffshootTheme

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        setContent {
            OffshootTheme {
                OffshootApp()
            }
        }
    }
}
