import SwiftUI

struct ImportTextView: View {
    @Environment(\.dismiss) private var dismiss

    let initialTitle: String
    let initialText: String
    let source: ReadingItem.Source
    let onSave: (String, String, ReadingItem.Source, Bool) -> Void

    @State private var title: String
    @State private var text: String
    @State private var playImmediately = false

    init(
        initialTitle: String = "",
        initialText: String = "",
        source: ReadingItem.Source = .pasted,
        onSave: @escaping (String, String, ReadingItem.Source, Bool) -> Void
    ) {
        self.initialTitle = initialTitle
        self.initialText = initialText
        self.source = source
        self.onSave = onSave
        _title = State(initialValue: initialTitle)
        _text = State(initialValue: initialText)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Title") {
                    TextField("Reading title", text: $title)
                        .textInputAutocapitalization(.sentences)
                        .accessibilityIdentifier("import-title")
                }

                Section("Text") {
                    TextEditor(text: $text)
                        .frame(minHeight: 260)
                        .accessibilityLabel("Reading text")
                        .accessibilityIdentifier("import-text")
                }

                Section {
                    Toggle("Start reading after saving", isOn: $playImmediately)
                }
            }
            .navigationTitle("Add Reading")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(title, text, source, playImmediately)
                        dismiss()
                    }
                    .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .accessibilityIdentifier("save-reading")
                }
            }
        }
    }
}
