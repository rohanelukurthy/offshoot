import PhotosUI
import Shared
import SwiftUI
import UIKit

struct QuickSnapView: View {
    @Environment(\.comfortStyle) private var comfort
    @Environment(\.saveToPhotosEnabled) private var saveToPhotosEnabled

    let onOpenTimeline: (String) -> Void

    @State private var gardenViewModel: GardenViewModel = KoinHelper.shared.gardenViewModel()
    @State private var selectedPlantingId: String?
    @State private var activeTimelineViewModel: PlantingTimelineViewModel?
    @State private var isShowingCamera = false
    @State private var cameraNotice: CameraAvailability?
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var pendingCaptureData: PendingSnapshotData?
    @State private var isShowingAddPlantingSheet = false
    @State private var lastSavedConfirmation: SavedSnapshotBanner?

    var body: some View {
        Observing(gardenViewModel.uiState) { state in
            let activeSummary = resolveSelectedSummary(in: state.plantings)

            ConservatoryCanvas {
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        headerView

                        if let confirmation = lastSavedConfirmation {
                            savedConfirmationCard(confirmation)
                        }

                        if state.isLoading {
                            ProgressView()
                                .tint(QuietConservatory.primary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 64)
                        } else if state.plantings.isEmpty {
                            noPlantingsCard
                        } else if let activeSummary {
                            plantingSelectorSection(
                                summaries: state.plantings,
                                selected: activeSummary
                            )
                            captureActionsSection(selected: activeSummary)

                            if let cameraNotice {
                                cameraUnavailableBanner(availability: cameraNotice)
                            }
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 12)
                    .padding(.bottom, 32)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .fullScreenCover(isPresented: $isShowingCamera) {
                CameraPickerView(
                    onImageCaptured: { jpegData in
                        isShowingCamera = false
                        pendingCaptureData = PendingSnapshotData(jpegData: jpegData)
                    },
                    onCancel: {
                        isShowingCamera = false
                    }
                )
                .ignoresSafeArea()
            }
            .onChange(of: selectedPhotoItem) { _, newItem in
                guard let newItem else { return }
                Task {
                    if let rawData = try? await newItem.loadTransferable(type: Data.self) {
                        let jpegData =
                            UIImage(data: rawData)?.normalizedJpegData(compressionQuality: 0.88)
                            ?? rawData
                        pendingCaptureData = PendingSnapshotData(jpegData: jpegData)
                    }
                    selectedPhotoItem = nil
                }
            }
            .sheet(item: $pendingCaptureData) { pending in
                if let target = resolveSelectedSummary(in: state.plantings) {
                    CaptureSnapshotSheet(
                        jpegData: pending.jpegData,
                        plantingName: target.planting.name,
                        willBeBaseline: target.snapshotCount == 0
                    ) { note in
                        let data = pending.jpegData
                        let timelineVM = KoinHelper.shared.plantingTimelineViewModel(
                            plantingId: target.planting.id
                        )
                        activeTimelineViewModel = timelineVM
                        timelineVM.captureSnapshot(
                            imageBytes: data.toKotlinByteArray(),
                            note: note,
                            capturedAt: nil
                        )
                        lastSavedConfirmation = SavedSnapshotBanner(
                            plantingId: target.planting.id,
                            plantingName: target.planting.name
                        )
                        if saveToPhotosEnabled {
                            Task {
                                await PhotoLibrarySaver.saveCopyIfAuthorized(jpegData: data)
                            }
                        }
                    }
                }
            }
            .sheet(isPresented: $isShowingAddPlantingSheet) {
                AddEditPlantingSheet(
                    mode: .create,
                    spaces: state.spaces,
                    initialSpaceId: state.spaces.first?.id
                ) { result in
                    switch result {
                    case .createInExistingSpace(let spaceId, let name, let style, let species):
                        gardenViewModel.createPlanting(
                            spaceId: spaceId,
                            name: name,
                            arrangementStyle: style,
                            speciesLabel: species
                        )
                    case .createWithNewSpace(let spaceName, let name, let style, let species):
                        gardenViewModel.createSpaceAndPlanting(
                            spaceName: spaceName,
                            plantingName: name,
                            arrangementStyle: style,
                            speciesLabel: species
                        )
                    case .update:
                        break
                    }
                }
            }
        }
    }

    private func resolveSelectedSummary(in summaries: [PlantingSummary]) -> PlantingSummary? {
        if let selectedPlantingId,
            let match = summaries.first(where: { $0.planting.id == selectedPlantingId })
        {
            return match
        }
        return summaries.first
    }

    private var headerView: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Quick Capture")
                .font(BotanicalTypography.eyebrow)
                .foregroundStyle(QuietConservatory.muted)

            Text("Snap a Photo")
                .font(BotanicalTypography.screenTitle)
                .foregroundStyle(QuietConservatory.ink)
        }
    }

    private var noPlantingsCard: some View {
        VStack(spacing: 16) {
            Image(systemName: "camera")
                .font(.system(size: 28))
                .foregroundStyle(QuietConservatory.primary)
                .frame(width: 60, height: 60)
                .background(Circle().fill(QuietConservatory.surfaceTint))

            VStack(spacing: 6) {
                Text("Add a Planting First")
                    .font(BotanicalTypography.sectionTitle)
                    .foregroundStyle(QuietConservatory.ink)

                Text(
                    "Choose a pot, flower bed, or green corner to track, then take your first Baseline snapshot."
                )
                .font(BotanicalTypography.body)
                .foregroundStyle(QuietConservatory.muted)
                .multilineTextAlignment(.center)
            }

            Button {
                isShowingAddPlantingSheet = true
            } label: {
                Text("Add Your First Pot or Patch")
                    .font(.headline)
                    .foregroundStyle(QuietConservatory.onPrimary)
                    .frame(maxWidth: .infinity, minHeight: max(comfort.minTapHeight, 50))
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(QuietConservatory.primary)
                    )
            }
            .buttonStyle(.plain)
        }
        .conservatoryCard(padding: 24)
        .padding(.top, 12)
    }

    private func plantingSelectorSection(
        summaries: [PlantingSummary],
        selected: PlantingSummary
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("For Planting")
                .font(BotanicalTypography.eyebrow)
                .foregroundStyle(QuietConservatory.muted)

            Menu {
                ForEach(summaries, id: \.planting.id) { summary in
                    Button {
                        selectedPlantingId = summary.planting.id
                    } label: {
                        let subtitle = summary.spaceName.isEmpty ? "" : " (\(summary.spaceName))"
                        Label(
                            "\(summary.planting.name)\(subtitle)",
                            systemImage: summary.planting.arrangementStyle.symbolName
                        )
                    }
                }
            } label: {
                HStack(spacing: 14) {
                    let thumbPath = selected.latestSnapshot.map {
                        gardenViewModel.resolvePhotoPath(relativePath: $0.thumbnailPath)
                    }
                    SnapshotImageView(filePath: thumbPath) {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(QuietConservatory.surfaceTint)
                            .overlay {
                                Image(systemName: selected.planting.arrangementStyle.symbolName)
                                    .foregroundStyle(QuietConservatory.primary)
                            }
                    }
                    .frame(width: 48, height: 48)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                    VStack(alignment: .leading, spacing: 2) {
                        Text(selected.planting.name)
                            .font(BotanicalTypography.cardTitle)
                            .foregroundStyle(QuietConservatory.ink)
                        Text(
                            selected.spaceName.isEmpty
                                ? selected.planting.arrangementStyle.displayName
                                : "\(selected.spaceName) · \(selected.planting.arrangementStyle.displayName)"
                        )
                        .font(BotanicalTypography.caption)
                        .foregroundStyle(QuietConservatory.muted)
                    }

                    Spacer()

                    Image(systemName: "chevron.up.chevron.down")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(QuietConservatory.primary)
                }
                .frame(minHeight: comfort.minTapHeight)
                .conservatoryCard()
            }
            .buttonStyle(.plain)
        }
    }

    private func captureActionsSection(selected: PlantingSummary) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(
                selected.snapshotCount == 0
                    ? "Take Your Baseline Snapshot"
                    : "Add to Growth Timeline"
            )
            .font(BotanicalTypography.eyebrow)
            .foregroundStyle(QuietConservatory.muted)

            Button {
                Task {
                    let availability = await CameraAccess.checkAvailability()
                    switch availability {
                    case .ready:
                        cameraNotice = nil
                        isShowingCamera = true
                    case .permissionDenied, .hardwareUnavailable:
                        cameraNotice = availability
                    }
                }
            } label: {
                HStack(spacing: 14) {
                    Image(systemName: "camera")
                        .font(.title2)
                        .foregroundStyle(QuietConservatory.onPrimary)
                        .frame(width: 48, height: 48)
                        .background(
                            Circle().fill(QuietConservatory.onPrimary.opacity(0.16))
                        )

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Open Camera")
                            .font(.headline)
                            .foregroundStyle(QuietConservatory.onPrimary)
                        Text("Capture a fresh snapshot now")
                            .font(.subheadline)
                            .foregroundStyle(QuietConservatory.onPrimary.opacity(0.85))
                    }

                    Spacer()
                }
                .padding(16)
                .frame(minHeight: max(comfort.minTapHeight, 72))
                .background(
                    RoundedRectangle(cornerRadius: comfort.cardCornerRadius, style: .continuous)
                        .fill(QuietConservatory.primary)
                )
            }
            .buttonStyle(.plain)

            PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                ChooseFromPhotosCardLabel()
            }
            .buttonStyle(.plain)
        }
    }

    private func savedConfirmationCard(_ banner: SavedSnapshotBanner) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .font(.title3)
                .foregroundStyle(QuietConservatory.primary)

            VStack(alignment: .leading, spacing: 2) {
                Text("Snapshot Saved")
                    .font(BotanicalTypography.cardTitle)
                    .foregroundStyle(QuietConservatory.ink)
                Text("Added to \(banner.plantingName)")
                    .font(BotanicalTypography.caption)
                    .foregroundStyle(QuietConservatory.muted)
            }

            Spacer()

            Button("View") {
                lastSavedConfirmation = nil
                onOpenTimeline(banner.plantingId)
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(QuietConservatory.onPrimary)
            .padding(.horizontal, 14)
            .frame(minHeight: 38)
            .background(Capsule().fill(QuietConservatory.primary))
        }
        .conservatoryCard(padding: 14)
    }

    private func cameraUnavailableBanner(availability: CameraAvailability) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(
                availability == .permissionDenied
                    ? "Camera Access Is Off"
                    : "Camera Not Available Here"
            )
            .font(BotanicalTypography.cardTitle)
            .foregroundStyle(QuietConservatory.ink)

            Text(
                availability == .permissionDenied
                    ? "Enable Camera access in Settings to snap photos directly, or use Choose from Photos above."
                    : "This device doesn't have an active camera. Use Choose from Photos above to import a snapshot."
            )
            .font(.subheadline)
            .foregroundStyle(QuietConservatory.muted)

            HStack(spacing: 14) {
                if availability == .permissionDenied {
                    Button("Open Settings") {
                        CameraAccess.openAppSettings()
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(QuietConservatory.primary)
                }

                Button("Dismiss") {
                    cameraNotice = nil
                }
                .font(.subheadline.weight(.medium))
                .foregroundStyle(QuietConservatory.muted)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .conservatoryCard()
    }
}

private struct ChooseFromPhotosCardLabel: View {
    @Environment(\.comfortStyle) private var comfort

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "photo.on.rectangle")
                .font(.title2)
                .foregroundStyle(QuietConservatory.primary)
                .frame(width: 48, height: 48)
                .background(Circle().fill(QuietConservatory.surfaceTint))

            VStack(alignment: .leading, spacing: 2) {
                Text("Choose from Photos")
                    .font(.headline)
                    .foregroundStyle(QuietConservatory.ink)
                Text("Import a photo already in your library")
                    .font(.subheadline)
                    .foregroundStyle(QuietConservatory.muted)
            }

            Spacer()
        }
        .frame(minHeight: max(comfort.minTapHeight, 72))
        .conservatoryCard(padding: 16)
    }
}

private struct SavedSnapshotBanner: Equatable {
    let plantingId: String
    let plantingName: String
}
