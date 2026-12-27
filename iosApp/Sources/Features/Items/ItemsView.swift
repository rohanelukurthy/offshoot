import Shared
import SwiftUI

struct ItemsView: View {
    @State private var viewModel: ItemsViewModel = KoinHelper.shared.itemsViewModel()
    @State private var isShowingAddSheet = false

    var body: some View {
        Observing(viewModel.uiState) { state in
            ZStack(alignment: .bottomTrailing) {
                Group {
                    if state.items.isEmpty {
                        ContentUnavailableView(
                            "No Items Yet",
                            systemImage: "checklist",
                            description: Text("Tap Add Item to save your first note in local Room storage.")
                        )
                    } else {
                        List {
                            if let statusMessage = state.statusMessage {
                                Section {
                                    HStack {
                                        Text(statusMessage)
                                            .font(.footnote)
                                            .foregroundStyle(.secondary)
                                        Spacer()
                                        Button("Dismiss") {
                                            viewModel.dismissStatusMessage()
                                        }
                                        .font(.footnote)
                                    }
                                }
                            }

                            Section {
                                ForEach(state.items, id: \.id) { item in
                                    ItemRowView(item: item) {
                                        viewModel.toggleCompleted(item: item)
                                    }
                                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                        Button(role: .destructive) {
                                            viewModel.deleteItem(id: item.id)
                                        } label: {
                                            Label("Delete", systemImage: "trash")
                                        }
                                    }
                                }
                            }
                        }
                        .refreshable {
                            viewModel.refresh()
                        }
                    }
                }

                // Custom iOS 26 Liquid Glass floating action control
                GlassEffectContainer {
                    Button {
                        isShowingAddSheet = true
                    } label: {
                        Label("Add Item", systemImage: "plus")
                            .font(.headline)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 12)
                    }
                    .glassEffect(.regular.interactive(), in: .capsule)
                }
                .padding(.trailing, 20)
                .padding(.bottom, 20)
            }
            .navigationTitle("Items")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if state.isRefreshing {
                        ProgressView()
                    } else {
                        Button {
                            viewModel.refresh()
                        } label: {
                            Image(systemName: "arrow.clockwise")
                        }
                        .accessibilityLabel("Sync from server")
                    }
                }
            }
            .sheet(isPresented: $isShowingAddSheet) {
                AddItemSheet { title, note in
                    viewModel.addItem(title: title, note: note)
                }
                .presentationDetents([.medium])
            }
        }
    }
}

private struct ItemRowView: View {
    let item: Item
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(item.isCompleted ? Color.accentColor : .secondary)
                    .font(.title3)

                VStack(alignment: .leading, spacing: 2) {
                    Text(item.title)
                        .strikethrough(item.isCompleted)
                        .foregroundStyle(item.isCompleted ? .secondary : .primary)

                    if !item.note.isEmpty {
                        Text(item.note)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(.vertical, 2)
        }
        .buttonStyle(.plain)
    }
}

private struct AddItemSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var note = ""

    let onAdd: (String, String) -> Void

    var body: some View {
        NavigationStack {
            Form {
                TextField("Title", text: $title)
                TextField("Note (optional)", text: $note, axis: .vertical)
                    .lineLimit(2...4)
            }
            .navigationTitle("New Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        onAdd(title, note)
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}
