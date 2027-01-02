import Shared
import SwiftUI

enum SpaceEditorMode: Identifiable {
    case create
    case rename(Space)

    var id: String {
        switch self {
        case .create:
            return "create"
        case .rename(let space):
            return "rename-\(space.id)"
        }
    }

    var title: String {
        switch self {
        case .create:
            return "New Space"
        case .rename:
            return "Rename Space"
        }
    }

    var confirmLabel: String {
        switch self {
        case .create:
            return "Add"
        case .rename:
            return "Save"
        }
    }
}

struct SpaceEditorSheet: View {
    @Environment(\.dismiss) private var dismiss

    let mode: SpaceEditorMode
    let onSave: (String) -> Void

    @State private var name: String

    init(mode: SpaceEditorMode, onSave: @escaping (String) -> Void) {
        self.mode = mode
        self.onSave = onSave
        switch mode {
        case .create:
            _name = State(initialValue: "")
        case .rename(let space):
            _name = State(initialValue: space.name)
        }
    }

    private var canSubmit: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            ZStack {
                QuietConservatory.paper.ignoresSafeArea()

                VStack(alignment: .leading, spacing: 14) {
                    Text("Name an area where you keep your plants, like Living Room, Front Porch, or Backyard.")
                        .font(BotanicalTypography.body)
                        .foregroundStyle(QuietConservatory.muted)

                    TextField("Space name", text: $name)
                        .textInputAutocapitalization(.words)
                        .font(BotanicalTypography.body)
                        .foregroundStyle(QuietConservatory.ink)
                        .conservatoryCard()

                    Spacer()
                }
                .padding(18)
            }
            .navigationTitle(mode.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(mode.confirmLabel) {
                        onSave(name)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .disabled(!canSubmit)
                }
            }
        }
        .presentationDetents([.medium])
    }
}
