import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            Tab("Items", systemImage: "checklist") {
                NavigationStack {
                    ItemsView()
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
