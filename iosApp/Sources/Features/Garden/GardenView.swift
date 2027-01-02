import Shared
import SwiftUI

struct GardenView: View {
    @Environment(\.comfortStyle) private var comfort

    @State private var viewModel: GardenViewModel = KoinHelper.shared.gardenViewModel()
    @State private var isShowingAddPlantingSheet = false
    @State private var spaceEditorTarget: SpaceEditorMode?
    @State private var spacePendingDelete: Space?
    @State private var plantingPendingDelete: PlantingSummary?

    let onSelectPlanting: (String) -> Void

    var body: some View {
        Observing(viewModel.uiState) { state in
            ConservatoryCanvas {
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        headerView(hasSpaces: !state.spaces.isEmpty)

                        if let errorMessage = state.errorMessage {
                            errorBanner(message: errorMessage)
                        }

                        if !state.spaces.isEmpty {
                            spacesFilterBar(state: state)
                        }

                        if state.isLoading {
                            loadingState
                        } else if state.plantings.isEmpty {
                            emptyState(state: state)
                        } else {
                            plantingsList(state: state)
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 12)
                    .padding(.bottom, 32)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $isShowingAddPlantingSheet) {
                AddEditPlantingSheet(
                    mode: .create,
                    spaces: state.spaces,
                    initialSpaceId: state.selectedSpaceId ?? state.spaces.first?.id
                ) { result in
                    switch result {
                    case .createInExistingSpace(let spaceId, let name, let style, let species):
                        viewModel.createPlanting(
                            spaceId: spaceId,
                            name: name,
                            arrangementStyle: style,
                            speciesLabel: species
                        )
                    case .createWithNewSpace(let spaceName, let name, let style, let species):
                        viewModel.createSpaceAndPlanting(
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
            .sheet(item: $spaceEditorTarget) { mode in
                SpaceEditorSheet(mode: mode) { name in
                    switch mode {
                    case .create:
                        viewModel.createSpace(name: name)
                    case .rename(let space):
                        viewModel.renameSpace(spaceId: space.id, name: name)
                    }
                }
            }
            .alert(
                "Delete Space?",
                isPresented: Binding(
                    get: { spacePendingDelete != nil },
                    set: { if !$0 { spacePendingDelete = nil } }
                ),
                presenting: spacePendingDelete
            ) { space in
                Button("Delete", role: .destructive) {
                    viewModel.deleteSpace(spaceId: space.id)
                    spacePendingDelete = nil
                }
                Button("Cancel", role: .cancel) {
                    spacePendingDelete = nil
                }
            } message: { space in
                Text(
                    "Deleting \"\(space.name)\" also removes all plantings and snapshots inside it from this device."
                )
            }
            .alert(
                "Delete Planting?",
                isPresented: Binding(
                    get: { plantingPendingDelete != nil },
                    set: { if !$0 { plantingPendingDelete = nil } }
                ),
                presenting: plantingPendingDelete
            ) { summary in
                Button("Delete", role: .destructive) {
                    viewModel.deletePlanting(plantingId: summary.planting.id)
                    plantingPendingDelete = nil
                }
                Button("Cancel", role: .cancel) {
                    plantingPendingDelete = nil
                }
            } message: { summary in
                Text(
                    "Deleting \"\(summary.planting.name)\" removes all \(summary.snapshotCount) snapshot(s) in its timeline."
                )
            }
        }
    }

    private func headerView(hasSpaces: Bool) -> some View {
        HStack(alignment: .bottom, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Your Spaces")
                    .font(BotanicalTypography.eyebrow)
                    .foregroundStyle(QuietConservatory.muted)

                Text("My Garden")
                    .font(BotanicalTypography.screenTitle)
                    .foregroundStyle(QuietConservatory.ink)
            }

            Spacer(minLength: 8)

            Menu {
                Button {
                    isShowingAddPlantingSheet = true
                } label: {
                    Label("New Planting", systemImage: "leaf")
                }

                Button {
                    spaceEditorTarget = .create
                } label: {
                    Label("New Space", systemImage: "square.grid.2x2")
                }
            } label: {
                Label("Add", systemImage: "plus")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(QuietConservatory.onPrimary)
                    .padding(.horizontal, 16)
                    .frame(minHeight: comfort.minTapHeight)
                    .background(Capsule().fill(QuietConservatory.primary))
            }
            .accessibilityLabel(hasSpaces ? "Add Planting or Space" : "Add your first planting")
        }
    }

    private func spacesFilterBar(state: GardenUiState) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                SpaceFilterPill(
                    title: "All",
                    isSelected: state.selectedSpaceId == nil
                ) {
                    viewModel.selectSpace(spaceId: nil)
                }

                ForEach(state.spaces, id: \.id) { space in
                    SpaceFilterPill(
                        title: space.name,
                        isSelected: state.selectedSpaceId == space.id
                    ) {
                        let nextId = state.selectedSpaceId == space.id ? nil : space.id
                        viewModel.selectSpace(spaceId: nextId)
                    }
                    .contextMenu {
                        Button {
                            spaceEditorTarget = .rename(space)
                        } label: {
                            Label("Rename Space", systemImage: "pencil")
                        }

                        Button(role: .destructive) {
                            spacePendingDelete = space
                        } label: {
                            Label("Delete Space", systemImage: "trash")
                        }
                    }
                }

                Button {
                    spaceEditorTarget = .create
                } label: {
                    Label("Space", systemImage: "plus")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(QuietConservatory.primary)
                        .padding(.horizontal, 14)
                        .frame(minHeight: comfort.minTapHeight)
                        .background(
                            Capsule()
                                .fill(QuietConservatory.surfaceTint)
                        )
                        .overlay(
                            Capsule()
                                .strokeBorder(comfort.cardBorderColor, lineWidth: comfort.cardBorderWidth)
                        )
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Add new Space")
            }
            .padding(.vertical, 2)
        }
    }

    private var loadingState: some View {
        VStack(spacing: 12) {
            ProgressView()
                .tint(QuietConservatory.primary)
            Text("Opening your garden…")
                .font(BotanicalTypography.body)
                .foregroundStyle(QuietConservatory.muted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 64)
    }

    private func emptyState(state: GardenUiState) -> some View {
        let selectedSpaceName = state.spaces.first { $0.id == state.selectedSpaceId }?.name

        return VStack(spacing: 16) {
            Image(systemName: "leaf")
                .font(.system(size: 30, weight: .regular))
                .foregroundStyle(QuietConservatory.primary)
                .frame(width: 60, height: 60)
                .background(Circle().fill(QuietConservatory.surfaceTint))

            VStack(spacing: 6) {
                Text(
                    selectedSpaceName.map { "Nothing in \($0) yet" }
                        ?? "Your Garden Awaits"
                )
                .font(BotanicalTypography.sectionTitle)
                .foregroundStyle(QuietConservatory.ink)
                .multilineTextAlignment(.center)

                Text(
                    selectedSpaceName != nil
                        ? "Add a pot, flower bed, or green corner to start documenting how this space grows."
                        : "Track indoor pots, outdoor flower beds, and green corners over time—stored privately on your phone."
                )
                .font(BotanicalTypography.body)
                .foregroundStyle(QuietConservatory.muted)
                .multilineTextAlignment(.center)
            }

            Button {
                isShowingAddPlantingSheet = true
            } label: {
                Text(
                    selectedSpaceName != nil
                        ? "Add Planting Here"
                        : "Add Your First Pot or Patch"
                )
                .font(.headline)
                .foregroundStyle(QuietConservatory.onPrimary)
                .frame(maxWidth: .infinity, minHeight: max(comfort.minTapHeight, 50))
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(QuietConservatory.primary)
                )
            }
            .buttonStyle(.plain)
            .padding(.top, 4)
        }
        .conservatoryCard(padding: 24)
        .padding(.top, 18)
    }

    private func plantingsList(state: GardenUiState) -> some View {
        LazyVStack(spacing: 12) {
            ForEach(state.plantings, id: \.planting.id) { summary in
                let thumbPath = summary.latestSnapshot.map {
                    viewModel.resolvePhotoPath(relativePath: $0.thumbnailPath)
                }

                Button {
                    onSelectPlanting(summary.planting.id)
                } label: {
                    PlantingSummaryCard(
                        summary: summary,
                        thumbnailFilePath: thumbPath
                    )
                }
                .buttonStyle(.plain)
                .contextMenu {
                    Button {
                        onSelectPlanting(summary.planting.id)
                    } label: {
                        Label("Open Timeline", systemImage: "clock")
                    }

                    Button(role: .destructive) {
                        plantingPendingDelete = summary
                    } label: {
                        Label("Delete Planting", systemImage: "trash")
                    }
                }
            }
        }
    }

    private func errorBanner(message: String) -> some View {
        HStack(alignment: .center, spacing: 12) {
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
        .conservatoryCard(padding: 14)
    }
}

private struct SpaceFilterPill: View {
    @Environment(\.comfortStyle) private var comfort

    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(isSelected ? .semibold : .medium))
                .foregroundStyle(isSelected ? QuietConservatory.paper : QuietConservatory.ink)
                .padding(.horizontal, 16)
                .frame(minHeight: comfort.minTapHeight)
                .background(
                    Capsule()
                        .fill(isSelected ? QuietConservatory.ink : comfort.cardBackground)
                )
                .overlay(
                    Capsule()
                        .strokeBorder(
                            isSelected ? Color.clear : comfort.cardBorderColor,
                            lineWidth: comfort.cardBorderWidth
                        )
                )
        }
        .buttonStyle(.plain)
    }
}

private struct PlantingSummaryCard: View {
    @Environment(\.comfortStyle) private var comfort

    let summary: PlantingSummary
    let thumbnailFilePath: String?

    var body: some View {
        let dayNumber = summary.latestSnapshot.flatMap { latest in
            GardenDateFormatter.relativeDayNumber(
                from: summary.baselineSnapshot?.capturedAt,
                to: latest.capturedAt
            )
        }

        HStack(alignment: .center, spacing: 14) {
            ZStack(alignment: .bottomLeading) {
                SnapshotImageView(filePath: thumbnailFilePath) {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(QuietConservatory.surfaceTint)
                        .overlay {
                            Image(systemName: summary.planting.arrangementStyle.symbolName)
                                .font(.title3)
                                .foregroundStyle(QuietConservatory.primary)
                        }
                }
                .frame(width: 68, height: 68)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(comfort.cardBorderColor, lineWidth: 0.75)
                )

                if let dayNumber {
                    Text("Day \(dayNumber)")
                        .font(BotanicalTypography.badge)
                        .monospacedDigit()
                        .foregroundStyle(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(
                            Capsule().fill(Color.black.opacity(0.62))
                        )
                        .padding(5)
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(summary.planting.name)
                        .font(BotanicalTypography.cardTitle)
                        .foregroundStyle(QuietConservatory.ink)
                        .lineLimit(2)

                    Spacer(minLength: 4)

                    Label(
                        summary.planting.arrangementStyle.displayName,
                        systemImage: summary.planting.arrangementStyle.symbolName
                    )
                    .font(BotanicalTypography.caption)
                    .foregroundStyle(QuietConservatory.muted)
                    .lineLimit(1)
                }

                if let species = summary.planting.speciesLabel, !species.isEmpty {
                    Text(species)
                        .font(BotanicalTypography.species)
                        .foregroundStyle(QuietConservatory.muted)
                        .lineLimit(1)
                }

                Text(snapshotSummaryLine)
                    .font(BotanicalTypography.caption)
                    .monospacedDigit()
                    .foregroundStyle(QuietConservatory.muted)
                    .lineLimit(2)
            }

            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(QuietConservatory.muted.opacity(0.75))
        }
        .frame(minHeight: 72)
        .conservatoryCard()
    }

    private var snapshotSummaryLine: String {
        let countText =
            summary.snapshotCount == 0
            ? "No snapshots yet"
            : summary.snapshotCount == 1
                ? "1 snapshot"
                : "\(summary.snapshotCount) snapshots"
        if summary.spaceName.isEmpty {
            return countText
        }
        return "\(summary.spaceName) · \(countText)"
    }
}
