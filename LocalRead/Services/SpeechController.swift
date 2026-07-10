@preconcurrency import AVFoundation
import Foundation

@MainActor
final class SpeechController: NSObject, ObservableObject {
    enum PlaybackState: Equatable {
        case idle
        case playing
        case paused
    }

    @Published private(set) var state: PlaybackState = .idle
    @Published private(set) var activeItemID: UUID?
    @Published private(set) var spokenUTF16Offset = 0

    var onProgress: ((UUID, Int) -> Void)?
    var onFinish: ((UUID) -> Void)?

    private let synthesizer = AVSpeechSynthesizer()
    private var baseUTF16Offset = 0
    private var activeUtterance: AVSpeechUtterance?

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    var isPlaying: Bool { state == .playing }
    var isPaused: Bool { state == .paused }

    func play(item: ReadingItem, preferences: ReadingPreferences) {
        activeUtterance = nil
        synthesizer.stopSpeaking(at: .immediate)

        var itemToRead = item
        if itemToRead.progressUTF16Offset >= itemToRead.textUTF16Length {
            itemToRead.updateProgress(to: 0)
        }

        activeItemID = itemToRead.id
        baseUTF16Offset = itemToRead.progressUTF16Offset
        spokenUTF16Offset = baseUTF16Offset

        let utterance = AVSpeechUtterance(string: itemToRead.remainingText)
        utterance.rate = min(max(preferences.speechRate, AVSpeechUtteranceMinimumSpeechRate), AVSpeechUtteranceMaximumSpeechRate)
        if let identifier = preferences.voiceIdentifier,
           let voice = AVSpeechSynthesisVoice(identifier: identifier) {
            utterance.voice = voice
        }
        utterance.preUtteranceDelay = 0.05
        utterance.postUtteranceDelay = 0.08
        activeUtterance = utterance
        state = .playing
        synthesizer.speak(utterance)
    }

    func togglePause() {
        switch state {
        case .playing:
            if synthesizer.pauseSpeaking(at: .word) {
                state = .paused
            }
        case .paused:
            if synthesizer.continueSpeaking() {
                state = .playing
            }
        case .idle:
            break
        }
    }

    func stop() {
        activeUtterance = nil
        synthesizer.stopSpeaking(at: .immediate)
        state = .idle
        activeItemID = nil
    }
}

extension SpeechController: @preconcurrency AVSpeechSynthesizerDelegate {
    func speechSynthesizer(
        _ synthesizer: AVSpeechSynthesizer,
        willSpeakRangeOfSpeechString characterRange: NSRange,
        utterance: AVSpeechUtterance
    ) {
        guard utterance === activeUtterance, let activeItemID else { return }
        spokenUTF16Offset = baseUTF16Offset + characterRange.location + characterRange.length
        onProgress?(activeItemID, spokenUTF16Offset)
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        guard utterance === activeUtterance, let activeItemID else { return }
        activeUtterance = nil
        state = .idle
        self.activeItemID = nil
        onFinish?(activeItemID)
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        guard utterance === activeUtterance else { return }
        activeUtterance = nil
        state = .idle
    }
}
