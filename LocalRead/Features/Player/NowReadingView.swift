import SwiftUI

struct NowReadingView: View {
    @ObservedObject var workspace: ReadingWorkspace
    @ObservedObject private var speech: SpeechController

    init(workspace: ReadingWorkspace) {
        self.workspace = workspace
        _speech = ObservedObject(wrappedValue: workspace.speech)
    }

    var body: some View {
        Group {
            if let item = workspace.currentItem {
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(item.title)
                                .font(.title2.bold())
                                .accessibilityAddTraits(.isHeader)
                            HStack {
                                Text(item.source.label)
                                Spacer()
                                Text(item.progressFraction, format: .percent.precision(.fractionLength(0)))
                            }
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            ProgressView(value: item.progressFraction)
                                .accessibilityLabel("Reading progress")
                        }

                        Divider()

                        Text(item.text)
                            .font(.body)
                            .lineSpacing(6)
                            .textSelection(.enabled)
                            .accessibilityLabel("Reading text")
                    }
                    .frame(maxWidth: 720, alignment: .leading)
                    .padding()
                }
                .safeAreaInset(edge: .bottom) {
                    PlaybackControls(workspace: workspace, speech: speech)
                }
            } else {
                ContentUnavailableView(
                    "Nothing Queued",
                    systemImage: "waveform.slash"
                )
            }
        }
        .navigationTitle("Now Reading")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct PlaybackControls: View {
    @ObservedObject var workspace: ReadingWorkspace
    @ObservedObject var speech: SpeechController

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 28) {
                Button(action: workspace.restartCurrentItem) {
                    Image(systemName: "backward.end.fill")
                }
                .accessibilityLabel("Restart reading")

                Button(action: workspace.moveBack) {
                    Image(systemName: "gobackward")
                }
                .accessibilityLabel("Move back")

                Button(action: workspace.togglePlayback) {
                    Image(systemName: speech.isPlaying ? "pause.fill" : "play.fill")
                        .font(.title2)
                        .frame(width: 52, height: 52)
                }
                .buttonStyle(.borderedProminent)
                .buttonBorderShape(.circle)
                .accessibilityLabel(speech.isPlaying ? "Pause reading" : "Continue reading")
                .accessibilityIdentifier("playback-toggle")

                Button(action: workspace.playNext) {
                    Image(systemName: "forward.end.fill")
                }
                .accessibilityLabel("Next reading")
                .disabled(workspace.queuedItems.count < 2)
            }
            .font(.title3)
            .frame(maxWidth: .infinity)

            HStack {
                Image(systemName: "tortoise")
                    .accessibilityHidden(true)
                Slider(
                    value: Binding(
                        get: { Double(workspace.snapshot.preferences.speechRate) },
                        set: { workspace.updateSpeechRate(Float($0)) }
                    ),
                    in: 0.35...0.62
                )
                .accessibilityLabel("Speech rate")
                Image(systemName: "hare")
                    .accessibilityHidden(true)
            }
        }
        .padding(.horizontal)
        .padding(.top, 12)
        .padding(.bottom, 8)
        .background(.regularMaterial)
    }
}
