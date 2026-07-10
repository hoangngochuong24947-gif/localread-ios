import Foundation

enum IntentCommand: Codable, Equatable {
    case importClipboard(text: String)
    case continueReading
}

enum IntentHandoffStore {
    private static let key = "localread.pending-intent-command"

    static func submit(_ command: IntentCommand, defaults: UserDefaults = .standard) {
        guard let data = try? JSONEncoder().encode(command) else { return }
        defaults.set(data, forKey: key)
    }

    static func consume(defaults: UserDefaults = .standard) -> IntentCommand? {
        guard let data = defaults.data(forKey: key),
              let command = try? JSONDecoder().decode(IntentCommand.self, from: data) else {
            return nil
        }
        defaults.removeObject(forKey: key)
        return command
    }
}
