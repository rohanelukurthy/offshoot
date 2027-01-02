import Shared
import SwiftUI

enum OffshootTab: Hashable {
    case garden
    case snap
    case settings
}

struct RootTabView: View {
    @Environment(\.dynamicTypeSize) private var osDynamicTypeSize
    @Environment(\.colorSchemeContrast) private var colorSchemeContrast
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.legibilityWeight) private var legibilityWeight

    @State private var settingsViewModel: SettingsViewModel = KoinHelper.shared.settingsViewModel()
    @State private var selectedTab: OffshootTab = .garden
    @State private var gardenPath: [String] = []

    var body: some View {
        Observing(settingsViewModel.uiState) { settingsState in
            let comfortStyle = ComfortStyle.resolve(
                comfortViewEnabled: settingsState.comfortViewEnabled,
                dynamicTypeSize: osDynamicTypeSize,
                colorSchemeContrast: colorSchemeContrast,
                reduceTransparency: reduceTransparency,
                legibilityWeight: legibilityWeight
            )

            TabView(selection: $selectedTab) {
                Tab("Garden", systemImage: "leaf", value: OffshootTab.garden) {
                    NavigationStack(path: $gardenPath) {
                        GardenView(
                            onSelectPlanting: { plantingId in
                                gardenPath.append(plantingId)
                            }
                        )
                        .navigationDestination(for: String.self) { plantingId in
                            PlantingTimelineView(plantingId: plantingId)
                        }
                    }
                    .applyTabBarContrast(comfortStyle)
                }

                Tab("Snap", systemImage: "camera", value: OffshootTab.snap) {
                    NavigationStack {
                        QuickSnapView(
                            onOpenTimeline: { plantingId in
                                gardenPath = [plantingId]
                                selectedTab = .garden
                            }
                        )
                    }
                    .applyTabBarContrast(comfortStyle)
                }

                Tab("Settings", systemImage: "gearshape", value: OffshootTab.settings) {
                    NavigationStack {
                        SettingsView(
                            viewModel: settingsViewModel,
                            osAccessibilityEnhanced: comfortStyle.osAccessibilityEnhanced
                        )
                    }
                    .applyTabBarContrast(comfortStyle)
                }
            }
            .tint(QuietConservatory.primary)
            .environment(\.comfortStyle, comfortStyle)
            .environment(\.saveToPhotosEnabled, settingsState.saveToPhotosEnabled)
            .environment(
                \.dynamicTypeSize,
                osDynamicTypeSize.bumpedForComfortView(settingsState.comfortViewEnabled)
            )
        }
    }
}

extension View {
    @ViewBuilder
    fileprivate func applyTabBarContrast(_ comfort: ComfortStyle) -> some View {
        if comfort.prefersSolidSurfaces {
            self
                .toolbarBackground(QuietConservatory.card, for: .tabBar)
                .toolbarBackgroundVisibility(.visible, for: .tabBar)
        } else {
            self
        }
    }
}
