import Foundation

public actor ReadingStore {
    public enum StoreError: LocalizedError {
        case unableToCreateApplicationSupport

        public var errorDescription: String? {
            switch self {
            case .unableToCreateApplicationSupport:
                "LocalRead could not create its local storage folder."
            }
        }
    }

    private let fileURL: URL
    private let fileManager: FileManager
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    public init(fileURL: URL, fileManager: FileManager = .default) {
        self.fileURL = fileURL
        self.fileManager = fileManager
        encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        decoder = JSONDecoder()
    }

    public static func defaultFileURL(fileManager: FileManager = .default) -> URL {
        let baseURL = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? fileManager.temporaryDirectory
        return baseURL
            .appendingPathComponent("LocalRead", isDirectory: true)
            .appendingPathComponent("reading-library.json", isDirectory: false)
    }

    public func load() throws -> ReadingSnapshot {
        guard fileManager.fileExists(atPath: fileURL.path) else {
            return ReadingSnapshot()
        }
        let data = try Data(contentsOf: fileURL)
        var snapshot = try decoder.decode(ReadingSnapshot.self, from: data)
        snapshot.normalize()
        return snapshot
    }

    public func save(_ snapshot: ReadingSnapshot) throws {
        let directoryURL = fileURL.deletingLastPathComponent()
        try fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        let data = try encoder.encode(snapshot)
#if os(iOS)
        try data.write(to: fileURL, options: [.atomic, .completeFileProtectionUnlessOpen])
#else
        try data.write(to: fileURL, options: [.atomic])
#endif
    }
}
