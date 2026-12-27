package com.offshoot.android.ui

import androidx.compose.foundation.layout.padding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.Checklist
import androidx.compose.material.icons.outlined.Settings
import androidx.compose.material3.Icon
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.navigation.NavDestination.Companion.hasRoute
import androidx.navigation.NavGraph.Companion.findStartDestination
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.currentBackStackEntryAsState
import androidx.navigation.compose.rememberNavController
import com.offshoot.android.ui.items.ItemsScreen
import com.offshoot.android.ui.settings.SettingsScreen
import kotlinx.serialization.Serializable

@Serializable
data object ItemsRoute

@Serializable
data object SettingsRoute

private data class TopLevelDestination<T : Any>(
    val label: String,
    val route: T,
    val icon: ImageVector,
)

private val topLevelDestinations =
    listOf(
        TopLevelDestination("Items", ItemsRoute, Icons.Outlined.Checklist),
        TopLevelDestination("Settings", SettingsRoute, Icons.Outlined.Settings),
    )

@Composable
fun OffshootApp() {
    val navController = rememberNavController()
    val backStackEntry by navController.currentBackStackEntryAsState()
    val currentDestination = backStackEntry?.destination

    Scaffold(
        bottomBar = {
            NavigationBar {
                topLevelDestinations.forEach { destination ->
                    val selected = currentDestination?.hasRoute(destination.route::class) == true
                    NavigationBarItem(
                        selected = selected,
                        onClick = {
                            navController.navigate(destination.route) {
                                popUpTo(navController.graph.findStartDestination().id) {
                                    saveState = true
                                }
                                launchSingleTop = true
                                restoreState = true
                            }
                        },
                        icon = { Icon(destination.icon, contentDescription = destination.label) },
                        label = { Text(destination.label) },
                    )
                }
            }
        },
    ) { innerPadding ->
        NavHost(
            navController = navController,
            startDestination = ItemsRoute,
            modifier = Modifier.padding(innerPadding),
        ) {
            composable<ItemsRoute> { ItemsScreen() }
            composable<SettingsRoute> { SettingsScreen() }
        }
    }
}
