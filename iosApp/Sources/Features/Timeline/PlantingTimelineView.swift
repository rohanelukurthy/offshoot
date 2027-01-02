import PhotosUI
import Shared
import SwiftUI
import UIKit

struct PlantingTimelineView: View {
    @Environment(\.comfortStyle) private var comfort
    @Environment(\.saveToPhotosEnabled) private var saveToPhotosEnabled
    @Environment(\.dismiss) private var dismiss

    let plantingId: String

    @State private var viewModel: PlantingTimelineViewModel
    @State private var gardenViewModel: GardenViewModel = KoinHelper.shared.gardenViewModel()

    @State private var isShowingCamera = false
    @State private var cameraNotice: CameraAvailability?
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var pendingCaptureData: PendingSnapshotData?

    @State private var isShowingEditPlanting = false
    @State private var isShowingDeletePlantingAlert = false
    @State private var snapshotForDetail: SnapshotSelection?
    @State private var snapshotForNoteEdit: SnapshotSelection?
    @State private var snapshotPendingDelete: Snapshot?

    init(plantingId: String) {
        self.plantingId = plantingId
        _viewModel = State(
            initialValue: KoinHelper.shared.plantingTimelineViewModel(plantingId: plantingId)
        )
    }

    var body: some View {
        Observing(viewModel.uiState, gardenViewModel.uiState) { state, gardenState in
            ConservatoryCanvas {
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        if let planting = state.planting {
                            plantingHeader(planting: planting, spaceName: state.spaceName)
                            captureActionBar

                            if let cameraNotice {
                                cameraUnavailableBanner(availability: cameraNotice)
                            }

                            if state.isSavingSnapshot {
                                savingBanner
                            }

                            if let errorMessage = state.errorMessage {
                                errorBanner(message: errorMessage)
                            }

                            if state.snapshots.isEmpty {
                                emptyTimelineCard
                            } else {
                                timelineFeed(state: state)
                            }
                        } else if state.isLoading {
                            ProgressView()
                                .tint(QuietConservatory.primary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 64)
                        } else {
                            ContentUnavailableView(
                                "Planting Not Found",
                                systemImage: "leaf",
                                description: Text("This planting may have been deleted.")
                            )
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 8)
                    .padding(.bottom, 32)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if state.planting != nil {
                    ToolbarItem(placement: .topBarTrailing) {
                        Menu {
                            Button {
                                isShowingEditPlanting = true
                            } label: {
                                Label("Edit Planting", systemImage: "pencil")
                            }

                            Button(role: .destructive) {
                                isShowingDeletePlantingAlert = true
                            } label: {
                                Label("Delete Planting", systemImage: "trash")
                            }
                        } label: {
                            Image(systemName: "ellipsis.circle")
                                .foregroundStyle(QuietConservatory.primary)
                        }
                        .accessibilityLabel("Planting options")
                    }
                }
            }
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
                CaptureSnapshotSheet(
                    jpegData: pending.jpegData,
                    plantingName: state.planting?.name ?? "Planting",
                    willBeBaseline: state.snapshots.isEmpty
                ) { note in
                    let data = pending.jpegData
                    viewModel.captureSnapshot(
                        imageBytes: data.toKotlinByteArray(),
                        note: note,
                        capturedAt: nil
                    )
                    if saveToPhotosEnabled {
                        Task {
                            await PhotoLibrarySaver.saveCopyIfAuthorized(jpegData: data)
                        }
                    }
                }
            }
            .sheet(isPresented: $isShowingEditPlanting) {
                if let planting = state.planting {
                    AddEditPlantingSheet(
                        mode: .edit(planting),
                        spaces: gardenState.spaces,
                        initialSpaceId: planting.spaceId
                    ) { result in
                        if case .update(let spaceId, let name, let style, let species) = result {
                            viewModel.updatePlanting(
                                spaceId: spaceId,
                                name: name,
                                arrangementStyle: style,
                                speciesLabel: species
                            )
                        }
                    }
                }
            }
            .sheet(item: $snapshotForNoteEdit) { selection in
                EditSnapshotNoteSheet(initialNote: selection.snapshot.note) { updatedNote in
                    viewModel.updateSnapshotNote(snapshotId: selection.snapshot.id, note: updatedNote)
                }
            }
            .fullScreenCover(item: $snapshotForDetail) { selection in
                let snapshot = selection.snapshot
                SnapshotDetailView(
                    snapshot: snapshot,
                    imagePath: viewModel.resolvePhotoPath(relativePath: snapshot.imagePath),
                    dayNumber: GardenDateFormatter.relativeDayNumber(
                        from: state.baselineSnapshot?.capturedAt,
                        to: snapshot.capturedAt
                    ),
                    onUpdateNote: { updatedNote in
                        viewModel.updateSnapshotNote(snapshotId: snapshot.id, note: updatedNote)
                    },
                    onSetBaseline: {
                        viewModel.setBaseline(snapshotId: snapshot.id)
                    },
                    onDelete: {
                        viewModel.deleteSnapshot(snapshotId: snapshot.id)
                    }
                )
            }
            .alert("Delete Planting?", isPresented: $isShowingDeletePlantingAlert) {
                Button("Delete", role: .destructive) {
                    gardenViewModel.deletePlanting(plantingId: plantingId)
                    dismiss()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text(
                    "This deletes \"\(state.planting?.name ?? "this planting")\" and all \(state.snapshots.count) snapshot(s) from this device."
                )
            }
            .alert(
                "Delete Snapshot?",
                isPresented: Binding(
                    get: { snapshotPendingDelete != nil },
                    set: { if !$0 { snapshotPendingDelete = nil } }
                ),
                presenting: snapshotPendingDelete
            ) { snapshot in
                Button("Delete", role: .destructive) {
                    viewModel.deleteSnapshot(snapshotId: snapshot.id)
                    snapshotPendingDelete = nil
                }
                Button("Cancel", role: .cancel) {
                    snapshotPendingDelete = nil
                }
            } message: { snapshot in
                Text(
                    snapshot.isBaseline
                        ? "This is your Baseline snapshot. If other snapshots remain, the oldest one will become your new Baseline."
                        : "This snapshot will be permanently removed from Offshoot."
                )
            }
        }
    }

    private func plantingHeader(planting: Planting, spaceName: String?) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(
                planting.arrangementStyle.displayName,
                systemImage: planting.arrangementStyle.symbolName
            )
            .font(BotanicalTypography.caption)
            .foregroundStyle(QuietConservatory.primary)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Capsule().fill(QuietConservatory.surfaceTint))

            Text(planting.name)
                .font(BotanicalTypography.screenTitle)
                .foregroundStyle(QuietConservatory.ink)

            let subtitleParts = [
                planting.speciesLabel?.trimmingCharacters(in: .whitespacesAndNewlines),
                spaceName,
            ].compactMap { value -> String? in
                guard let value, !value.isEmpty else { return nil }
                return value
            }

            if !subtitleParts.isEmpty {
                Text(subtitleParts.joined(separator: " · "))
                    .font(BotanicalTypography.species)
                    .foregroundStyle(QuietConservatory.muted)
            }
        }
    }

    private var captureActionBar: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 10) {
                takeSnapshotButton
                chooseFromPhotosButton
            }
            VStack(spacing: 10) {
                takeSnapshotButton
                chooseFromPhotosButton
            }
        }
    }

    private var takeSnapshotButton: some View {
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
            Label("Take Snapshot", systemImage: "camera")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(QuietConservatory.onPrimary)
                .frame(maxWidth: .infinity, minHeight: max(comfort.minTapHeight, 48))
                .padding(.horizontal, 12)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(QuietConservatory.primary)
                )
        }
        .buttonStyle(.plain)
    }

    private var chooseFromPhotosButton: some View {
        PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
            ChoosePhotoButtonLabel()
        }
        .buttonStyle(.plain)
    }

    private func cameraUnavailableBanner(availability: CameraAvailability) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "camera.badge.ellipsis")
                    .foregroundStyle(QuietConservatory.accent)
                VStack(alignment: .leading, spacing: 4) {
                    Text(
                        availability == .permissionDenied
                            ? "Camera Access Is Off"
                            : "Camera Not Available Here"
                    )
                    .font(BotanicalTypography.cardTitle)
                    .foregroundStyle(QuietConservatory.ink)

                    Text(
                        availability == .permissionDenied
                            ? "Allow camera access in Settings to take new snapshots directly, or pick a photo from your library."
                            : "This device doesn't have an active camera. You can still import snapshots using Choose Photo."
                    )
                    .font(.subheadline)
                    .foregroundStyle(QuietConservatory.muted)
                }
            }

            HStack(spacing: 12) {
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

    private var savingBanner: some View {
        HStack(spacing: 12) {
            ProgressView()
                .tint(QuietConservatory.primary)
            Text("Saving snapshot…")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(QuietConservatory.ink)
            Spacer()
        }
        .conservatoryCard(padding: 12)
    }

    private func errorBanner(message: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.circle")
                .foregroundStyle(QuietConservatory.destructive)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(QuietConservatory.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button("Dismiss") {
                viewModel.dismissError()
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(QuietConservatory.primary)
        }
        .conservatoryCard(padding: 12)
    }

    private var emptyTimelineCard: some View {
        VStack(spacing: 12) {
            Image(systemName: "camera.viewfinder")
                .font(.system(size: 28))
                .foregroundStyle(QuietConservatory.primary)
                .frame(width: 56, height: 56)
                .background(Circle().fill(QuietConservatory.surfaceTint))

            Text("Take Your Baseline Snapshot")
                .font(BotanicalTypography.sectionTitle)
                .foregroundStyle(QuietConservatory.ink)
                .multilineTextAlignment(.center)

            Text(
                "Your first snapshot becomes the Baseline reference so you can compare how this planting grows over weeks and seasons."
            )
            .font(BotanicalTypography.body)
            .foregroundStyle(QuietConservatory.muted)
            .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .conservatoryCard(padding: 24)
        .padding(.top, 8)
    }

    private func timelineFeed(state: PlantingTimelineUiState) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Growth Timeline")
                    .font(BotanicalTypography.eyebrow)
                    .foregroundStyle(QuietConservatory.muted)
                Spacer()
                Text("\(state.snapshots.count) \(state.snapshots.count == 1 ? "snapshot" : "snapshots")")
                    .font(BotanicalTypography.caption)
                    .monospacedDigit()
                    .foregroundStyle(QuietConservatory.muted)
            }

            ZStack(alignment: .leading) {
                Rectangle()
                    .fill(comfort.cardBorderColor)
                    .frame(width: 1.5)
                    .padding(.leading, 5.5)
                    .padding(.vertical, 16)

                LazyVStack(spacing: 16) {
                    ForEach(state.snapshots, id: \.id) { snapshot in
                        let dayNumber = GardenDateFormatter.relativeDayNumber(
                            from: state.baselineSnapshot?.capturedAt,
                            to: snapshot.capturedAt
                        )
                        TimelineSnapshotRow(
                            snapshot: snapshot,
                            imagePath: viewModel.resolvePhotoPath(relativePath: snapshot.imagePath),
                            dayNumber: dayNumber,
                            onTapPhoto: { snapshotForDetail = SnapshotSelection(snapshot: snapshot) },
                            onEditNote: { snapshotForNoteEdit = SnapshotSelection(snapshot: snapshot) },
                            onSetBaseline: { viewModel.setBaseline(snapshotId: snapshot.id) },
                            onDelete: { snapshotPendingDelete = snapshot }
                        )
                    }
                }
            }
        }
    }
}

private struct TimelineSnapshotRow: View {
    @Environment(\.comfortStyle) private var comfort

    let snapshot: Snapshot
    let imagePath: String
    let dayNumber: Int?
    let onTapPhoto: () -> Void
    let onEditNote: () -> Void
    let onSetBaseline: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Circle()
                .fill(snapshot.isBaseline ? QuietConservatory.primary : QuietConservatory.accent)
                .frame(width: 12, height: 12)
                .overlay(
                    Circle()
                        .strokeBorder(QuietConservatory.paper, lineWidth: 2)
                )
                .padding(.top, 18)

            VStack(alignment: .leading, spacing: 10) {
                Button(action: onTapPhoto) {
                    SnapshotImageView(filePath: imagePath) {
                        Rectangle()
                            .fill(QuietConservatory.surfaceTint)
                            .overlay {
                                ProgressView()
                                    .tint(QuietConservatory.primary)
                            }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 210)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(
                    "View full snapshot from \(GardenDateFormatter.fullDate(epochMillis: snapshot.capturedAt))"
                )

                HStack(alignment: .center, spacing: 8) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(dateHeading)
                            .font(BotanicalTypography.cardTitle)
                            .monospacedDigit()
                            .foregroundStyle(QuietConservatory.ink)
                    }

                    Spacer(minLength: 4)

                    if snapshot.isBaseline {
                        Text("Baseline")
                            .font(BotanicalTypography.badge)
                            .foregroundStyle(QuietConservatory.primary)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(QuietConservatory.surfaceTint))
                    }

                    Menu {
                        Button(action: onEditNote) {
                            Label(snapshot.note.isEmpty ? "Add Note" : "Edit Note", systemImage: "pencil")
                        }

                        if !snapshot.isBaseline {
                            Button(action: onSetBaseline) {
                                Label("Set as Baseline", systemImage: "star")
                            }
                        }

                        Button(role: .destructive, action: onDelete) {
                            Label("Delete Snapshot", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(QuietConservatory.muted)
                            .frame(width: 36, height: 36)
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel("Snapshot actions")
                }

                if !snapshot.note.isEmpty {
                    Text(snapshot.note)
                        .font(BotanicalTypography.body)
                        .foregroundStyle(QuietConservatory.muted)
                }
            }
            .conservatoryCard(padding: 12)
        }
    }

    private var dateHeading: String {
        let short = GardenDateFormatter.shortDate(epochMillis: snapshot.capturedAt)
        if snapshot.isBaseline {
            return "\(short) · Day 1"
        }
        if let dayNumber {
            return "\(short) · Day \(dayNumber)"
        }
        return short
    }
}

private struct ChoosePhotoButtonLabel: View {
    @Environment(\.comfortStyle) private var comfort

    var body: some View {
        Label("Choose Photo", systemImage: "photo.on.rectangle")
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(QuietConservatory.ink)
            .frame(maxWidth: .infinity, minHeight: max(comfort.minTapHeight, 48))
            .padding(.horizontal, 12)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(comfort.cardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(comfort.cardBorderColor, lineWidth: comfort.cardBorderWidth)
            )
    }
}

struct PendingSnapshotData: Identifiable {
    let id = UUID()
    let jpegData: Data
}

private struct SnapshotSelection: Identifiable {
    let snapshot: Snapshot
    var id: String { snapshot.id }
}
