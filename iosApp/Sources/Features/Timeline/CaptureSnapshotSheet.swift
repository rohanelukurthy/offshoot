import SwiftUI
import UIKit

struct CaptureSnapshotSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.comfortStyle) private var comfort

    let jpegData: Data
    let plantingName: String
    let willBeBaseline: Bool
    let onConfirm: (String) -> Void

    @State private var note = ""

    var body: some View {
        NavigationStack {
            ZStack {
                QuietConservatory.paper.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        if let preview = UIImage(data: jpegData) {
                            Image(uiImage: preview)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(maxWidth: .infinity)
                                .frame(height: 280)
                                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .strokeBorder(comfort.cardBorderColor, lineWidth: comfort.cardBorderWidth)
                                )
                        }

                        if willBeBaseline {
                            HStack(spacing: 10) {
                                Image(systemName: "star.circle")
                                    .foregroundStyle(QuietConservatory.primary)
                                Text("This first snapshot will be saved as your Baseline reference.")
                                    .font(.subheadline)
                                    .foregroundStyle(QuietConservatory.ink)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .conservatoryCard(padding: 12)
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Growth Note (optional)")
                                .font(BotanicalTypography.eyebrow)
                                .foregroundStyle(QuietConservatory.muted)

                            TextField(
                                "e.g., New leaf unfurled, moved closer to window",
                                text: $note,
                                axis: .vertical
                            )
                            .lineLimit(3...6)
                            .font(BotanicalTypography.body)
                            .foregroundStyle(QuietConservatory.ink)
                            .conservatoryCard()
                        }

                        Button {
                            onConfirm(note)
                            dismiss()
                        } label: {
                            Text("Save Snapshot")
                                .font(.headline)
                                .foregroundStyle(QuietConservatory.onPrimary)
                                .frame(maxWidth: .infinity, minHeight: max(comfort.minTapHeight, 52))
                                .background(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .fill(QuietConservatory.primary)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(18)
                }
            }
            .navigationTitle(plantingName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}

struct EditSnapshotNoteSheet: View {
    @Environment(\.dismiss) private var dismiss

    let onSave: (String) -> Void
    @State private var note: String

    init(initialNote: String, onSave: @escaping (String) -> Void) {
        self.onSave = onSave
        _note = State(initialValue: initialNote)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                QuietConservatory.paper.ignoresSafeArea()

                VStack(alignment: .leading, spacing: 12) {
                    Text("Capture what you noticed on this day.")
                        .font(BotanicalTypography.body)
                        .foregroundStyle(QuietConservatory.muted)

                    TextField("Add a note…", text: $note, axis: .vertical)
                        .lineLimit(3...6)
                        .font(BotanicalTypography.body)
                        .foregroundStyle(QuietConservatory.ink)
                        .conservatoryCard()

                    Spacer()
                }
                .padding(18)
            }
            .navigationTitle("Snapshot Note")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(note)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
        .presentationDetents([.medium])
    }
}
