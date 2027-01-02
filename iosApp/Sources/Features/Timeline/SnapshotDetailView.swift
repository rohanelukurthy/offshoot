import Shared
import SwiftUI

struct SnapshotDetailView: View {
    @Environment(\.dismiss) private var dismiss

    let snapshot: Snapshot
    let imagePath: String
    let dayNumber: Int?
    let onUpdateNote: (String) -> Void
    let onSetBaseline: () -> Void
    let onDelete: () -> Void

    @State private var currentScale: CGFloat = 1.0
    @State private var steadyScale: CGFloat = 1.0
    @State private var isEditingNote = false
    @State private var isConfirmingDelete = false
    @State private var localNote: String
    @State private var localIsBaseline: Bool

    init(
        snapshot: Snapshot,
        imagePath: String,
        dayNumber: Int?,
        onUpdateNote: @escaping (String) -> Void,
        onSetBaseline: @escaping () -> Void,
        onDelete: @escaping () -> Void
    ) {
        self.snapshot = snapshot
        self.imagePath = imagePath
        self.dayNumber = dayNumber
        self.onUpdateNote = onUpdateNote
        self.onSetBaseline = onSetBaseline
        self.onDelete = onDelete
        _localNote = State(initialValue: snapshot.note)
        _localIsBaseline = State(initialValue: snapshot.isBaseline)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                SnapshotImageView(filePath: imagePath, contentMode: .fit) {
                    ProgressView()
                        .tint(.white)
                }
                .scaleEffect(max(1.0, min(steadyScale * currentScale, 4.0)))
                .gesture(
                    MagnifyGesture()
                        .onChanged { value in
                            currentScale = value.magnification
                        }
                        .onEnded { value in
                            steadyScale = max(1.0, min(steadyScale * value.magnification, 4.0))
                            currentScale = 1.0
                        }
                )
                .onTapGesture(count: 2) {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        steadyScale = steadyScale > 1.0 ? 1.0 : 2.2
                    }
                }
                .ignoresSafeArea()

                VStack {
                    Spacer()

                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 8) {
                            Text(GardenDateFormatter.fullDate(epochMillis: snapshot.capturedAt))
                                .font(BotanicalTypography.cardTitle)
                                .monospacedDigit()
                                .foregroundStyle(.white)

                            if let dayNumber {
                                Text("· Day \(dayNumber)")
                                    .font(.subheadline.weight(.medium))
                                    .monospacedDigit()
                                    .foregroundStyle(.white.opacity(0.8))
                            }

                            Spacer()

                            if localIsBaseline {
                                Text("Baseline")
                                    .font(BotanicalTypography.badge)
                                    .foregroundStyle(QuietConservatory.onPrimary)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4)
                                    .background(Capsule().fill(QuietConservatory.primary))
                            }
                        }

                        if !localNote.isEmpty {
                            Text(localNote)
                                .font(BotanicalTypography.body)
                                .foregroundStyle(.white.opacity(0.9))
                        }
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        LinearGradient(
                            colors: [.clear, .black.opacity(0.78)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(.white)
                        .fontWeight(.semibold)
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button {
                            isEditingNote = true
                        } label: {
                            Label(localNote.isEmpty ? "Add Note" : "Edit Note", systemImage: "pencil")
                        }

                        if !localIsBaseline {
                            Button {
                                localIsBaseline = true
                                onSetBaseline()
                            } label: {
                                Label("Set as Baseline", systemImage: "star")
                            }
                        }

                        Button(role: .destructive) {
                            isConfirmingDelete = true
                        } label: {
                            Label("Delete Snapshot", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .foregroundStyle(.white)
                    }
                }
            }
            .toolbarBackground(.hidden, for: .navigationBar)
            .sheet(isPresented: $isEditingNote) {
                EditSnapshotNoteSheet(initialNote: localNote) { updated in
                    localNote = updated
                    onUpdateNote(updated)
                }
            }
            .alert("Delete Snapshot?", isPresented: $isConfirmingDelete) {
                Button("Delete", role: .destructive) {
                    onDelete()
                    dismiss()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This snapshot will be permanently removed from Offshoot.")
            }
        }
    }
}
