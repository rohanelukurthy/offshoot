import Shared
import SwiftUI

struct SettingsView: View {
    @State private var viewModel: SettingsViewModel = KoinHelper.shared.settingsViewModel()

    var body: some View {
        Observing(viewModel.uiState) { state in
            Form {
                Section {
                    Toggle(
                        "Show completed items",
                        isOn: Binding(
                            get: { state.showCompletedItems },
                            set: { viewModel.setShowCompletedItems(enabled: $0) }
                        )
                    )
                } header: {
                    Text("Display")
                } footer: {
                    Text("Persisted across launches via shared KMP DataStore.")
                }

                Section("Environment") {
                    LabeledContent("Mode", value: state.environmentName)
                    LabeledContent("API Base URL", value: state.apiBaseUrl)
                    LabeledContent("Debug Build", value: state.isDebug ? "Yes" : "No")
                }
            }
            .navigationTitle("Settings")
        }
    }
}
