import Shared
import SwiftUI

struct SettingsView: View {
    @Environment(\.comfortStyle) private var comfort

    let viewModel: SettingsViewModel
    let osAccessibilityEnhanced: Bool

    var body: some View {
        Observing(viewModel.uiState) { state in
            ConservatoryCanvas {
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        headerView
                        displaySection(state: state)
                        photosSection(state: state)
                        aboutSection(state: state)
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 12)
                    .padding(.bottom, 32)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var headerView: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Preferences")
                .font(BotanicalTypography.eyebrow)
                .foregroundStyle(QuietConservatory.muted)

            Text("Settings")
                .font(BotanicalTypography.screenTitle)
                .foregroundStyle(QuietConservatory.ink)
        }
    }

    private func displaySection(state: SettingsUiState) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Reading & Display")
                .font(BotanicalTypography.eyebrow)
                .foregroundStyle(QuietConservatory.muted)

            VStack(alignment: .leading, spacing: 12) {
                Toggle(
                    isOn: Binding(
                        get: { state.comfortViewEnabled },
                        set: { viewModel.setComfortViewEnabled(enabled: $0) }
                    )
                ) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Comfort View")
                            .font(BotanicalTypography.cardTitle)
                            .foregroundStyle(QuietConservatory.ink)
                        Text(
                            "Larger text, stronger card borders, and solid surfaces for easy reading indoors or in bright garden light."
                        )
                        .font(.subheadline)
                        .foregroundStyle(QuietConservatory.muted)
                    }
                    .padding(.trailing, 8)
                }
                .tint(QuietConservatory.primary)
                .frame(minHeight: comfort.minTapHeight)

                if osAccessibilityEnhanced && !state.comfortViewEnabled {
                    Divider()
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "accessibility")
                            .foregroundStyle(QuietConservatory.primary)
                        Text(
                            "Your iPhone accessibility settings are already enhancing text size and contrast automatically."
                        )
                        .font(.footnote)
                        .foregroundStyle(QuietConservatory.muted)
                    }
                }
            }
            .conservatoryCard()
        }
    }

    private func photosSection(state: SettingsUiState) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Photos & Storage")
                .font(BotanicalTypography.eyebrow)
                .foregroundStyle(QuietConservatory.muted)

            Toggle(
                isOn: Binding(
                    get: { state.saveToPhotosEnabled },
                    set: { viewModel.setSaveToPhotosEnabled(enabled: $0) }
                )
            ) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Also save to Photos")
                        .font(BotanicalTypography.cardTitle)
                        .foregroundStyle(QuietConservatory.ink)
                    Text(
                        "Keep an extra copy of new snapshots in your iPhone Photos library. Originals are always safely stored inside Offshoot."
                    )
                    .font(.subheadline)
                    .foregroundStyle(QuietConservatory.muted)
                }
                .padding(.trailing, 8)
            }
            .tint(QuietConservatory.primary)
            .frame(minHeight: comfort.minTapHeight)
            .conservatoryCard()
        }
    }

    private func aboutSection(state: SettingsUiState) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("About Offshoot")
                .font(BotanicalTypography.eyebrow)
                .foregroundStyle(QuietConservatory.muted)

            VStack(spacing: 12) {
                aboutRow(label: "Storage", value: "Private on-device")
                Divider()
                aboutRow(label: "Version", value: appVersion)
                if state.isDebug {
                    Divider()
                    aboutRow(label: "Environment", value: state.environmentName)
                }
            }
            .conservatoryCard()
        }
    }

    private func aboutRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(BotanicalTypography.body)
                .foregroundStyle(QuietConservatory.ink)
            Spacer()
            Text(value)
                .font(BotanicalTypography.body)
                .monospacedDigit()
                .foregroundStyle(QuietConservatory.muted)
        }
        .frame(minHeight: 32)
    }

    private var appVersion: String {
        let short = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(short) (\(build))"
    }
}
