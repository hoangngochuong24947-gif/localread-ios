import Foundation

public struct ReadingPreferences: Codable, Equatable, Sendable {
    public var speechRate: Float
    public var voiceIdentifier: String?
    public var automaticallyPlayNext: Bool

    public init(
        speechRate: Float = 0.48,
        voiceIdentifier: String? = nil,
        automaticallyPlayNext: Bool = true
    ) {
        self.speechRate = speechRate
        self.voiceIdentifier = voiceIdentifier
        self.automaticallyPlayNext = automaticallyPlayNext
    }
}

public struct ReadingSnapshot: Codable, Equatable, Sendable {
    public var items: [ReadingItem]
    public var queue: [UUID]
    public var currentItemID: UUID?
    public var preferences: ReadingPreferences

    public init(
        items: [ReadingItem] = [],
        queue: [UUID] = [],
        currentItemID: UUID? = nil,
        preferences: ReadingPreferences = ReadingPreferences()
    ) {
        self.items = items
        self.queue = queue
        self.currentItemID = currentItemID
        self.preferences = preferences
        normalize()
    }

    public var currentItem: ReadingItem? {
        guard let currentItemID else { return nil }
        return items.first { $0.id == currentItemID }
    }

    public var queuedItems: [ReadingItem] {
        queue.compactMap { id in items.first { $0.id == id } }
    }

    public mutating func add(_ item: ReadingItem, makeCurrent: Bool = false) {
        items.insert(item, at: 0)
        if !queue.contains(item.id) {
            queue.append(item.id)
        }
        if currentItemID == nil || makeCurrent {
            currentItemID = item.id
        }
        normalize()
    }

    public mutating func remove(id: UUID) {
        items.removeAll { $0.id == id }
        queue.removeAll { $0 == id }
        if currentItemID == id {
            currentItemID = queue.first
        }
        normalize()
    }

    public mutating func setCurrent(id: UUID) {
        guard items.contains(where: { $0.id == id }) else { return }
        currentItemID = id
        if !queue.contains(id) {
            queue.insert(id, at: 0)
        }
    }

    public mutating func updateProgress(id: UUID, offset: Int) {
        guard let index = items.firstIndex(where: { $0.id == id }) else { return }
        items[index].updateProgress(to: offset)
    }

    public func nextItem(after id: UUID) -> ReadingItem? {
        guard let index = queue.firstIndex(of: id) else { return nil }
        let nextIndex = queue.index(after: index)
        guard nextIndex < queue.endIndex else { return nil }
        let nextID = queue[nextIndex]
        return items.first { $0.id == nextID }
    }

    public mutating func normalize() {
        let validIDs = Set(items.map(\.id))
        var seen = Set<UUID>()
        queue = queue.filter { validIDs.contains($0) && seen.insert($0).inserted }

        for id in items.map(\.id) where !seen.contains(id) {
            queue.append(id)
            seen.insert(id)
        }

        if let currentItemID, !validIDs.contains(currentItemID) {
            self.currentItemID = queue.first
        } else if currentItemID == nil {
            currentItemID = queue.first
        }
    }
}
