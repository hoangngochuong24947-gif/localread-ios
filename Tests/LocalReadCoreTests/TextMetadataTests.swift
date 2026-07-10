import XCTest
@testable import LocalReadCore

final class TextMetadataTests: XCTestCase {
    func testSuggestedTitleUsesFirstNonEmptyLine() {
        XCTAssertEqual(
            TextMetadata.suggestedTitle(for: "\n  A useful heading  \nBody"),
            "A useful heading"
        )
    }

    func testEstimatedMinutesRoundsUp() {
        let text = Array(repeating: "word", count: 181).joined(separator: " ")
        XCTAssertEqual(TextMetadata.estimatedMinutes(for: text, wordsPerMinute: 180), 2)
    }

    func testUTF16ProgressHandlesEmojiSafely() {
        var item = ReadingItem(title: "Emoji", text: "A😀B", source: .pasted)
        item.updateProgress(to: 3)
        XCTAssertEqual(item.remainingText, "B")
    }
}
