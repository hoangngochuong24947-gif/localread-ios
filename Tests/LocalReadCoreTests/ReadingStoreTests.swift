import Foundation
import XCTest
@testable import LocalReadCore

final class ReadingStoreTests: XCTestCase {
    func testRoundTripPersistsLibraryAndPreferences() async throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: directory) }

        let store = ReadingStore(fileURL: directory.appendingPathComponent("library.json"))
        let item = ReadingItem(title: "Saved", text: "Local text", source: .clipboard, progressUTF16Offset: 3)
        let expected = ReadingSnapshot(
            items: [item],
            queue: [item.id],
            currentItemID: item.id,
            preferences: ReadingPreferences(speechRate: 0.55, voiceIdentifier: "voice", automaticallyPlayNext: false)
        )

        try await store.save(expected)
        let loaded = try await store.load()

        XCTAssertEqual(loaded, expected)
    }

    func testMissingStoreReturnsEmptySnapshot() async throws {
        let fileURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent("missing.json")
        let store = ReadingStore(fileURL: fileURL)

        let loaded = try await store.load()

        XCTAssertEqual(loaded, ReadingSnapshot())
    }
}
