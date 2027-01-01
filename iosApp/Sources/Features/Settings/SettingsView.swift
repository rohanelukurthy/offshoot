import Shared
import SwiftUI

struct SettingsView: View {
    @State private var viewModel: SettingsViewModel = KoinHelper.shared.settingsViewModel()

    var body: some View {
        Observing(viewModel.uiState) { state in
            Form {
                Section {
                    Toggle(
                        "Comfort View",
                        isOn: Binding(
                            get: { state.comfortViewEnabled },
                            set: { viewModel.setComfortViewEnabled(enabled: $0) }
                        )
                    )
                    Toggle(
                        "Also save to Photos",
                        isOn: Binding(
                            get: { state.saveToPhotosEnabled },
                            set: { viewModel.setSaveToPhotosEnabled(enabled: $0) }
                        )
                    )
                } header: {
                    Text("Preferences")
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
