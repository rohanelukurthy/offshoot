import Shared
import SwiftUI

enum PlantingEditorMode {
    case create
    case edit(Planting)

    var title: String {
        switch self {
        case .create:
            return "New Planting"
        case .edit:
            return "Edit Planting"
        }
    }

    var saveLabel: String {
        switch self {
        case .create:
            return "Add"
        case .edit:
            return "Save"
        }
    }
}

enum PlantingEditorResult {
    case createInExistingSpace(
        spaceId: String,
        name: String,
        arrangementStyle: ArrangementStyle,
        speciesLabel: String?
    )
    case createWithNewSpace(
        spaceName: String,
        name: String,
        arrangementStyle: ArrangementStyle,
        speciesLabel: String?
    )
    case update(
        spaceId: String,
        name: String,
        arrangementStyle: ArrangementStyle,
        speciesLabel: String?
    )
}

struct AddEditPlantingSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.comfortStyle) private var comfort

    private static let newSpaceTag = "__new_space__"

    let mode: PlantingEditorMode
    let spaces: [Space]
    let onSave: (PlantingEditorResult) -> Void

    @State private var selectedSpaceId: String
    @State private var newSpaceName: String = ""
    @State private var name: String
    @State private var arrangementStyle: ArrangementStyle
    @State private var speciesLabel: String

    init(
        mode: PlantingEditorMode,
        spaces: [Space],
        initialSpaceId: String?,
        onSave: @escaping (PlantingEditorResult) -> Void
    ) {
        self.mode = mode
        self.spaces = spaces
        self.onSave = onSave

        switch mode {
        case .create:
            let fallbackSpaceId = initialSpaceId ?? spaces.first?.id ?? Self.newSpaceTag
            _selectedSpaceId = State(initialValue: fallbackSpaceId)
            _name = State(initialValue: "")
            _arrangementStyle = State(initialValue: .pot)
            _speciesLabel = State(initialValue: "")
        case .edit(let planting):
            _selectedSpaceId = State(initialValue: planting.spaceId)
            _name = State(initialValue: planting.name)
            _arrangementStyle = State(initialValue: planting.arrangementStyle)
            _speciesLabel = State(initialValue: planting.speciesLabel ?? "")
        }
    }

    private var isCreatingNewSpaceInline: Bool {
        if case .create = mode {
            return spaces.isEmpty || selectedSpaceId == Self.newSpaceTag
        }
        return false
    }

    private var canSubmit: Bool {
        let hasName = !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        guard hasName else { return false }
        if isCreatingNewSpaceInline {
            return !newSpaceName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
        return !selectedSpaceId.isEmpty
    }

    var body: some View {
        NavigationStack {
            ZStack {
                QuietConservatory.paper.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        spaceSection
                        nameAndSpeciesSection
                        arrangementStyleSection
                    }
                    .padding(18)
                }
            }
            .navigationTitle(mode.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(mode.saveLabel) {
                        submit()
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .disabled(!canSubmit)
                }
            }
        }
    }

    private var spaceSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Space")
                .font(BotanicalTypography.eyebrow)
                .foregroundStyle(QuietConservatory.muted)

            VStack(alignment: .leading, spacing: 12) {
                if !spaces.isEmpty {
                    Picker("Space", selection: $selectedSpaceId) {
                        ForEach(spaces, id: \.id) { space in
                            Text(space.name).tag(space.id)
                        }
                        if case .create = mode {
                            Text("Create a new Space…").tag(Self.newSpaceTag)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(QuietConservatory.primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .frame(minHeight: comfort.minTapHeight)
                }

                if isCreatingNewSpaceInline {
                    TextField(
                        "New Space name (e.g., Living Room)",
                        text: $newSpaceName
                    )
                    .textInputAutocapitalization(.words)
                    .font(BotanicalTypography.body)
                    .foregroundStyle(QuietConservatory.ink)
                    .padding(.vertical, 8)
                    .padding(.horizontal, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(QuietConservatory.paper)
                    )
                }
            }
            .conservatoryCard()
        }
    }

    private var nameAndSpeciesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Details")
                .font(BotanicalTypography.eyebrow)
                .foregroundStyle(QuietConservatory.muted)

            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Name")
                        .font(BotanicalTypography.caption)
                        .foregroundStyle(QuietConservatory.muted)
                    TextField("e.g., Desk Monstera or Front Rose Bed", text: $name)
                        .textInputAutocapitalization(.words)
                        .font(BotanicalTypography.body)
                        .foregroundStyle(QuietConservatory.ink)
                }

                Divider()

                VStack(alignment: .leading, spacing: 4) {
                    Text("Species (optional)")
                        .font(BotanicalTypography.caption)
                        .foregroundStyle(QuietConservatory.muted)
                    TextField("e.g., Monstera deliciosa", text: $speciesLabel)
                        .textInputAutocapitalization(.sentences)
                        .font(BotanicalTypography.species)
                        .foregroundStyle(QuietConservatory.ink)
                }
            }
            .conservatoryCard()
        }
    }

    private var arrangementStyleSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("What are you tracking?")
                .font(BotanicalTypography.eyebrow)
                .foregroundStyle(QuietConservatory.muted)

            VStack(spacing: 10) {
                ForEach(
                    [ArrangementStyle.pot, ArrangementStyle.patch, ArrangementStyle.corner],
                    id: \.self
                ) { style in
                    let isSelected = arrangementStyle == style
                    Button {
                        arrangementStyle = style
                    } label: {
                        HStack(spacing: 14) {
                            Image(systemName: style.symbolName)
                                .font(.title3)
                                .foregroundStyle(
                                    isSelected ? QuietConservatory.onPrimary : QuietConservatory.primary
                                )
                                .frame(width: 40, height: 40)
                                .background(
                                    Circle()
                                        .fill(
                                            isSelected ? QuietConservatory.primary : QuietConservatory.surfaceTint
                                        )
                                )

                            VStack(alignment: .leading, spacing: 2) {
                                Text(style.displayName)
                                    .font(BotanicalTypography.cardTitle)
                                    .foregroundStyle(QuietConservatory.ink)
                                Text(style.descriptionText)
                                    .font(BotanicalTypography.caption)
                                    .foregroundStyle(QuietConservatory.muted)
                            }

                            Spacer()

                            Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                                .font(.title3)
                                .foregroundStyle(
                                    isSelected ? QuietConservatory.primary : QuietConservatory.muted.opacity(0.5)
                                )
                        }
                        .frame(minHeight: comfort.minTapHeight)
                        .conservatoryCard(padding: 12)
                        .overlay(
                            RoundedRectangle(cornerRadius: comfort.cardCornerRadius, style: .continuous)
                                .strokeBorder(
                                    isSelected ? QuietConservatory.primary : Color.clear,
                                    lineWidth: isSelected ? 2 : 0
                                )
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func submit() {
        let cleanedSpecies = speciesLabel.trimmingCharacters(in: .whitespacesAndNewlines)
        let optionalSpecies = cleanedSpecies.isEmpty ? nil : cleanedSpecies

        switch mode {
        case .create:
            if isCreatingNewSpaceInline {
                onSave(
                    .createWithNewSpace(
                        spaceName: newSpaceName,
                        name: name,
                        arrangementStyle: arrangementStyle,
                        speciesLabel: optionalSpecies
                    )
                )
            } else {
                onSave(
                    .createInExistingSpace(
                        spaceId: selectedSpaceId,
                        name: name,
                        arrangementStyle: arrangementStyle,
                        speciesLabel: optionalSpecies
                    )
                )
            }
        case .edit:
            onSave(
                .update(
                    spaceId: selectedSpaceId,
                    name: name,
                    arrangementStyle: arrangementStyle,
                    speciesLabel: optionalSpecies
                )
            )
        }
    }
}
