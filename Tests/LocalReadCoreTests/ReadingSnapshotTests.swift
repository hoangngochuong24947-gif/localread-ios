import XCTest
@testable import LocalReadCore

final class ReadingSnapshotTests: XCTestCase {
    func testAddingItemsMaintainsQueueAndCurrentSelection() {
        let first = ReadingItem(title: "First", text: "One", source: .pasted)
        let second = ReadingItem(title: "Second", text: "Two", source: .file)
        var snapshot = ReadingSnapshot()

        snapshot.add(first)
        snapshot.add(second)

        XCTAssertEqual(snapshot.currentItemID, first.id)
        XCTAssertEqual(snapshot.queue, [first.id, second.id])
        XCTAssertEqual(snapshot.items.map(\.id), [second.id, first.id])
    }

    func testRemovingCurrentItemAdvancesToNextQueuedItem() {
        let first = ReadingItem(title: "First", text: "One", source: .pasted)
        let second = ReadingItem(title: "Second", text: "Two", source: .file)
        var snapshot = ReadingSnapshot(items: [first, second], queue: [first.id, second.id], currentItemID: first.id)

        snapshot.remove(id: first.id)

        XCTAssertEqual(snapshot.currentItemID, second.id)
        XCTAssertEqual(snapshot.queue, [second.id])
    }

    func testNormalizeRemovesUnknownAndDuplicateQueueEntries() {
        let item = ReadingItem(title: "Only", text: "Text", source: .pasted)
        let unknownID = UUID()
        var snapshot = ReadingSnapshot(items: [item], queue: [item.id, unknownID, item.id])

        snapshot.normalize()

        XCTAssertEqual(snapshot.queue, [item.id])
    }

    func testNextItemUsesQueueOrderRatherThanLibraryOrder() {
        let first = ReadingItem(title: "First", text: "One", source: .pasted)
        let second = ReadingItem(title: "Second", text: "Two", source: .file)
        let snapshot = ReadingSnapshot(items: [second, first], queue: [first.id, second.id], currentItemID: first.id)

        XCTAssertEqual(snapshot.nextItem(after: first.id)?.id, second.id)
    }
}
