import SwiftUI
import UniformTypeIdentifiers
import UIKit

struct LibraryView: View {
    private enum Sheet: Identifiable {
        case editor(title: String, text: String, source: ReadingItem.Source)

        var id: String {
            switch self {
            case .editor(let title, let text, let source):
                "\(source.rawValue)-\(title)-\(text.count)"
            }
        }
    }

    @ObservedObject var workspace: ReadingWorkspace
    let showNowReading: () -> Void

    @State private var presentedSheet: Sheet?
    @State private var isImportingFile = false

    var body: some View {
        Group {
            if !workspace.isLoaded {
                ProgressView("Loading Library")
            } else if workspace.snapshot.items.isEmpty {
                ContentUnavailableView {
                    Label("No Readings", systemImage: "text.book.closed")
                } actions: {
                    Button {
                        presentedSheet = .editor(title: "", text: "", source: .pasted)
                    } label: {
                        Label("Add Text", systemImage: "square.and.pencil")
                    }
                    .buttonStyle(.borderedProminent)

                    Button {
                        importClipboard()
                    } label: {
                        Label("Paste Clipboard", systemImage: "doc.on.clipboard")
                    }
                    .buttonStyle(.bordered)
                }
            } else {
                List {
                    Section("Up Next") {
                        ForEach(workspace.queuedItems) { item in
                            ReadingRow(item: item, isCurrent: item.id == workspace.snapshot.currentItemID)
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    workspace.play(id: item.id)
                                    showNowReading()
                                }
                                .swipeActions(edge: .leading, allowsFullSwipe: true) {
                                    Button {
                                        workspace.play(id: item.id)
                                        showNowReading()
                                    } label: {
                                        Label("Read", systemImage: "play.fill")
                                    }
                                    .tint(.accentColor)
                                }
                                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                    Button(role: .destructive) {
                                        workspace.remove(id: item.id)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                        }
                        .onMove(perform: workspace.moveQueue)
                    }
                }
                .listStyle(.insetGrouped)
            }
        }
        .navigationTitle("LocalRead")
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                EditButton()
                    .disabled(workspace.queuedItems.count < 2)
            }
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button {
                        presentedSheet = .editor(title: "", text: "", source: .pasted)
                    } label: {
                        Label("Add Text", systemImage: "square.and.pencil")
                    }
                    Button(action: importClipboard) {
                        Label("Paste Clipboard", systemImage: "doc.on.clipboard")
                    }
                    Button {
                        isImportingFile = true
                    } label: {
                        Label("Import Text File", systemImage: "doc.badge.plus")
                    }
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel("Add reading")
            }
        }
        .sheet(item: $presentedSheet) { sheet in
            switch sheet {
            case .editor(let title, let text, let source):
                ImportTextView(initialTitle: title, initialText: text, source: source) {
                    workspace.addText(title: $0, text: $1, source: $2, playImmediately: $3)
                    if $3 { showNowReading() }
                }
            }
        }
        .fileImporter(
            isPresented: $isImportingFile,
            allowedContentTypes: [.plainText, .utf8PlainText],
            allowsMultipleSelection: false,
            onCompletion: handleFileImport
        )
    }

    private func importClipboard() {
        guard let text = UIPasteboard.general.string,
              !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            workspace.errorMessage = "The clipboard does not contain readable text."
            return
        }
        presentedSheet = .editor(
            title: TextMetadata.suggestedTitle(for: text, fallback: "Clipboard reading"),
            text: text,
            source: .clipboard
        )
    }

    private func handleFileImport(_ result: Result<[URL], Error>) {
        do {
            guard let url = try result.get().first else { return }
            let hasAccess = url.startAccessingSecurityScopedResource()
            defer { if hasAccess { url.stopAccessingSecurityScopedResource() } }
            let data = try Data(contentsOf: url)
            guard let text = String(data: data, encoding: .utf8) ?? String(data: data, encoding: .unicode) else {
                workspace.errorMessage = "LocalRead could not decode that text file."
                return
            }
            presentedSheet = .editor(
                title: url.deletingPathExtension().lastPathComponent,
                text: text,
                source: .file
            )
        } catch {
            workspace.errorMessage = error.localizedDescription
        }
    }
}

private struct ReadingRow: View {
    let item: ReadingItem
    let isCurrent: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(item.title)
                    .font(.headline)
                    .lineLimit(2)
                Spacer(minLength: 12)
                if isCurrent {
                    Image(systemName: "waveform")
                        .foregroundStyle(.tint)
                        .accessibilityLabel("Current reading")
                }
            }

            ProgressView(value: item.progressFraction)
                .accessibilityLabel("Reading progress")
                .accessibilityValue(Text(item.progressFraction, format: .percent))

            HStack {
                Text(item.source.label)
                Spacer()
                Text("\(TextMetadata.estimatedMinutes(for: item.text)) min")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(item.title), \(Int(item.progressFraction * 100)) percent complete")
        .accessibilityHint("Double tap to start reading")
    }
}
