import Foundation

public struct ReadingItem: Codable, Equatable, Identifiable, Sendable {
    public enum Source: String, Codable, CaseIterable, Sendable {
        case pasted
        case clipboard
        case file

        public var label: String {
            switch self {
            case .pasted: "Pasted text"
            case .clipboard: "Clipboard"
            case .file: "Text file"
            }
        }
    }

    public let id: UUID
    public var title: String
    public var text: String
    public var source: Source
    public var createdAt: Date
    public var updatedAt: Date
    public var progressUTF16Offset: Int

    public init(
        id: UUID = UUID(),
        title: String,
        text: String,
        source: Source,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        progressUTF16Offset: Int = 0
    ) {
        self.id = id
        self.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        self.text = text
        self.source = source
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.progressUTF16Offset = min(max(progressUTF16Offset, 0), (text as NSString).length)
    }

    public var textUTF16Length: Int {
        (text as NSString).length
    }

    public var progressFraction: Double {
        guard textUTF16Length > 0 else { return 0 }
        return Double(progressUTF16Offset) / Double(textUTF16Length)
    }

    public var remainingText: String {
        let offset = min(max(progressUTF16Offset, 0), textUTF16Length)
        return (text as NSString).substring(from: offset)
    }

    public mutating func updateProgress(to offset: Int) {
        progressUTF16Offset = min(max(offset, 0), textUTF16Length)
        updatedAt = Date()
    }
}
