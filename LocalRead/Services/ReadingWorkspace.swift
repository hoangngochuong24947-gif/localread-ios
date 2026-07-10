import Foundation

@MainActor
final class ReadingWorkspace: ObservableObject {
    @Published private(set) var snapshot = ReadingSnapshot()
    @Published private(set) var isLoaded = false
    @Published var errorMessage: String?

    let speech: SpeechController

    private let store: ReadingStore
    private var saveTask: Task<Void, Never>?

    init(store: ReadingStore, speech: SpeechController) {
        self.store = store
        self.speech = speech
        speech.onProgress = { [weak self] id, offset in
            self?.recordProgress(id: id, offset: offset)
        }
        speech.onFinish = { [weak self] id in
            self?.finishReading(id: id)
        }
    }

    deinit {
        saveTask?.cancel()
    }

    var currentItem: ReadingItem? { snapshot.currentItem }
    var queuedItems: [ReadingItem] { snapshot.queuedItems }

    func load() async {
        guard !isLoaded else { return }
        do {
            snapshot = try await store.load()
            isLoaded = true
        } catch {
            errorMessage = error.localizedDescription
            isLoaded = true
        }
    }

    func addText(title: String, text: String, source: ReadingItem.Source, playImmediately: Bool = false) {
        let cleanText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanText.isEmpty else {
            errorMessage = "Add some text before saving."
            return
        }

        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let item = ReadingItem(
            title: cleanTitle.isEmpty ? TextMetadata.suggestedTitle(for: cleanText) : cleanTitle,
            text: cleanText,
            source: source
        )
        snapshot.add(item, makeCurrent: playImmediately)
        scheduleSave()
        if playImmediately {
            play(id: item.id)
        }
    }

    func remove(id: UUID) {
        if speech.activeItemID == id {
            speech.stop()
        }
        snapshot.remove(id: id)
        scheduleSave()
    }

    func play(id: UUID) {
        guard let item = snapshot.items.first(where: { $0.id == id }) else { return }
        snapshot.setCurrent(id: id)
        scheduleSave()
        speech.play(item: item, preferences: snapshot.preferences)
    }

    func togglePlayback() {
        if speech.isPlaying || speech.isPaused {
            speech.togglePause()
        } else if let currentItem {
            play(id: currentItem.id)
        }
    }

    func restartCurrentItem() {
        guard let id = snapshot.currentItemID else { return }
        snapshot.updateProgress(id: id, offset: 0)
        play(id: id)
    }

    func moveBack() {
        guard let item = currentItem else { return }
        snapshot.updateProgress(id: item.id, offset: item.progressUTF16Offset - 240)
        play(id: item.id)
    }

    func playNext() {
        guard let currentID = snapshot.currentItemID,
              let next = snapshot.nextItem(after: currentID) else {
            speech.stop()
            return
        }
        snapshot.setCurrent(id: next.id)
        scheduleSave()
        speech.play(item: next, preferences: snapshot.preferences)
    }

    func moveQueue(from offsets: IndexSet, to destination: Int) {
        let sourceIndexes = offsets.sorted()
        let movingIDs = sourceIndexes.map { snapshot.queue[$0] }
        for index in sourceIndexes.reversed() {
            snapshot.queue.remove(at: index)
        }
        let removedBeforeDestination = sourceIndexes.filter { $0 < destination }.count
        let adjustedDestination = max(0, min(destination - removedBeforeDestination, snapshot.queue.count))
        snapshot.queue.insert(contentsOf: movingIDs, at: adjustedDestination)
        scheduleSave()
    }

    func updateSpeechRate(_ value: Float) {
        snapshot.preferences.speechRate = value
        scheduleSave()
    }

    func updateVoiceIdentifier(_ value: String?) {
        snapshot.preferences.voiceIdentifier = value
        scheduleSave()
    }

    func updateAutomaticallyPlayNext(_ value: Bool) {
        snapshot.preferences.automaticallyPlayNext = value
        scheduleSave()
    }

    func handlePendingIntent() {
        guard let command = IntentHandoffStore.consume() else { return }
        switch command {
        case .importClipboard(let text):
            addText(
                title: TextMetadata.suggestedTitle(for: text, fallback: "Clipboard reading"),
                text: text,
                source: .clipboard,
                playImmediately: true
            )
        case .continueReading:
            togglePlayback()
        }
    }

    func flush() async {
        saveTask?.cancel()
        do {
            try await store.save(snapshot)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func recordProgress(id: UUID, offset: Int) {
        snapshot.updateProgress(id: id, offset: offset)
        scheduleSave()
    }

    private func finishReading(id: UUID) {
        guard let item = snapshot.items.first(where: { $0.id == id }) else { return }
        snapshot.updateProgress(id: id, offset: item.textUTF16Length)
        scheduleSave()
        if snapshot.preferences.automaticallyPlayNext {
            playNext()
        }
    }

    private func scheduleSave() {
        saveTask?.cancel()
        let snapshotToSave = snapshot
        let store = store
        saveTask = Task {
            do {
                try await Task.sleep(for: .milliseconds(250))
                try Task.checkCancellation()
                try await store.save(snapshotToSave)
            } catch is CancellationError {
                return
            } catch {
                await MainActor.run { [weak self] in
                    self?.errorMessage = error.localizedDescription
                }
            }
        }
    }
}
