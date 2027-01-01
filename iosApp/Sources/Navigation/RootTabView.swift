import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            Tab("Garden", systemImage: "leaf") {
                NavigationStack {
                    GardenView()
                }
            }

            Tab("Settings", systemImage: "gearshape") {
                NavigationStack {
                    SettingsView()
                }
            }
        }
    }
}
