import Foundation

public enum TextMetadata {
    public static func suggestedTitle(for text: String, fallback: String = "Untitled reading") -> String {
        let firstLine = text
            .split(whereSeparator: \.isNewline)
            .map { String($0).trimmingCharacters(in: .whitespacesAndNewlines) }
            .first { !$0.isEmpty }

        guard let firstLine else { return fallback }
        if firstLine.count <= 72 { return firstLine }
        return String(firstLine.prefix(69)) + "..."
    }

    public static func wordCount(in text: String) -> Int {
        text.split { $0.isWhitespace || $0.isNewline }.count
    }

    public static func estimatedMinutes(for text: String, wordsPerMinute: Int = 180) -> Int {
        guard wordsPerMinute > 0 else { return 0 }
        return max(1, Int(ceil(Double(wordCount(in: text)) / Double(wordsPerMinute))))
    }
}
