import AppIntents
import UIKit

struct ReadClipboardIntent: AppIntent {
    static let title: LocalizedStringResource = "Read Clipboard"
    static let description = IntentDescription("Open LocalRead and start reading text from the clipboard.")
    static let openAppWhenRun = true

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        guard let text = UIPasteboard.general.string,
              !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return .result(dialog: "The clipboard does not contain readable text.")
        }

        IntentHandoffStore.submit(.importClipboard(text: text))
        return .result(dialog: "Starting the clipboard reading in LocalRead.")
    }
}

struct ContinueReadingIntent: AppIntent {
    static let title: LocalizedStringResource = "Continue Reading"
    static let description = IntentDescription("Open LocalRead and continue the current reading.")
    static let openAppWhenRun = true

    func perform() async throws -> some IntentResult & ProvidesDialog {
        IntentHandoffStore.submit(.continueReading)
        return .result(dialog: "Continuing in LocalRead.")
    }
}

struct LocalReadShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: ReadClipboardIntent(),
            phrases: [
                "Read my clipboard with \(.applicationName)",
                "Start clipboard reading in \(.applicationName)"
            ],
            shortTitle: "Read Clipboard",
            systemImageName: "doc.on.clipboard"
        )
        AppShortcut(
            intent: ContinueReadingIntent(),
            phrases: [
                "Continue reading with \(.applicationName)",
                "Resume \(.applicationName)"
            ],
            shortTitle: "Continue Reading",
            systemImageName: "play.fill"
        )
    }
}
