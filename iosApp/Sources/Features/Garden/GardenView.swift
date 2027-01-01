import Shared
import SwiftUI

struct GardenView: View {
    @State private var viewModel: GardenViewModel = KoinHelper.shared.gardenViewModel()
    @State private var isShowingAddSpaceSheet = false
    @State private var isShowingAddPlantingSheet = false

    var body: some View {
        Observing(viewModel.uiState) { state in
            Group {
                if state.isLoading {
                    ProgressView()
                } else if state.spaces.isEmpty {
                    ContentUnavailableView(
                        state.errorMessage == nil ? "Your Garden Awaits" : "Couldn't Load Garden",
                        systemImage: state.errorMessage == nil ? "leaf" : "exclamationmark.triangle",
                        description: Text(
                            state.errorMessage
                                ?? "Add a Space to start organizing your pots, patches, and corners."
                        )
                    )
                } else {
                    List {
                        if let errorMessage = state.errorMessage {
                            Section {
                                HStack {
                                    Text(errorMessage)
                                        .font(.footnote)
                                        .foregroundStyle(.secondary)
                                    Spacer()
                                    Button("Dismiss") {
                                        viewModel.dismissError()
                                    }
                                    .font(.footnote)
                                }
                            }
                        }

                        Section("Spaces") {
                            ForEach(state.spaces, id: \.id) { space in
                                HStack {
                                    Text(space.name)
                                    Spacer()
                                    if state.selectedSpaceId == space.id {
                                        Image(systemName: "checkmark")
                                            .foregroundStyle(Color.accentColor)
                                    }
                                }
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    let nextId = state.selectedSpaceId == space.id ? nil : space.id
                                    viewModel.selectSpace(spaceId: nextId)
                                }
                                .swipeActions(edge: .trailing) {
                                    Button(role: .destructive) {
                                        viewModel.deleteSpace(spaceId: space.id)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                            }
                        }

                        Section("Plantings") {
                            if state.plantings.isEmpty {
                                Text("No plantings yet. Tap + to add one.")
                                    .foregroundStyle(.secondary)
                            } else {
                                ForEach(state.plantings, id: \.planting.id) { summary in
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(summary.planting.name)
                                            .font(.headline)
                                        Text("\(summary.spaceName) · \(summary.snapshotCount) snapshot(s)")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    .swipeActions(edge: .trailing) {
                                        Button(role: .destructive) {
                                            viewModel.deletePlanting(plantingId: summary.planting.id)
                                        } label: {
                                            Label("Delete", systemImage: "trash")
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Garden")
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button {
                        isShowingAddSpaceSheet = true
                    } label: {
                        Image(systemName: "folder.badge.plus")
                    }
                    .accessibilityLabel("Add Space")

                    if !state.spaces.isEmpty {
                        Button {
                            isShowingAddPlantingSheet = true
                        } label: {
                            Image(systemName: "plus")
                        }
                        .accessibilityLabel("Add Planting")
                    }
                }
            }
            .sheet(isPresented: $isShowingAddSpaceSheet) {
                AddSpaceSheet { name in
                    viewModel.createSpace(name: name)
                }
                .presentationDetents([.medium])
            }
            .sheet(isPresented: $isShowingAddPlantingSheet) {
                AddPlantingSheet(
                    spaces: state.spaces,
                    initialSpaceId: state.selectedSpaceId ?? state.spaces.first?.id ?? ""
                ) { spaceId, name, arrangementStyle, species in
                    viewModel.createPlanting(
                        spaceId: spaceId,
                        name: name,
                        arrangementStyle: arrangementStyle,
                        speciesLabel: species.isEmpty ? nil : species
                    )
                }
                .presentationDetents([.medium])
            }
        }
    }
}

private struct AddSpaceSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""

    let onAdd: (String) -> Void

    var body: some View {
        NavigationStack {
            Form {
                TextField("Space name (e.g., Living Room)", text: $name)
            }
            .navigationTitle("New Space")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        onAdd(name)
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

private struct AddPlantingSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedSpaceId: String
    @State private var name = ""
    @State private var arrangementStyle: ArrangementStyle = .pot
    @State private var speciesLabel = ""

    let spaces: [Space]
    let onAdd: (String, String, ArrangementStyle, String) -> Void

    init(
        spaces: [Space],
        initialSpaceId: String,
        onAdd: @escaping (String, String, ArrangementStyle, String) -> Void
    ) {
        self.spaces = spaces
        _selectedSpaceId = State(initialValue: initialSpaceId)
        self.onAdd = onAdd
    }

    var body: some View {
        NavigationStack {
            Form {
                Picker("Space", selection: $selectedSpaceId) {
                    ForEach(spaces, id: \.id) { space in
                        Text(space.name).tag(space.id)
                    }
                }
                TextField("Planting name", text: $name)
                Picker("Arrangement", selection: $arrangementStyle) {
                    Text("Pot").tag(ArrangementStyle.pot)
                    Text("Patch").tag(ArrangementStyle.patch)
                    Text("Corner").tag(ArrangementStyle.corner)
                }
                TextField("Species (optional)", text: $speciesLabel)
            }
            .navigationTitle("New Planting")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        onAdd(selectedSpaceId, name, arrangementStyle, speciesLabel)
                        dismiss()
                    }
                    .disabled(
                        selectedSpaceId.isEmpty
                            || name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                    )
                }
            }
        }
    }
}
