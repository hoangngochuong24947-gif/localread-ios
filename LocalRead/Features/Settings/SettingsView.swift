import AVFoundation
import SwiftUI

struct SettingsView: View {
    @ObservedObject var workspace: ReadingWorkspace

    private var voices: [AVSpeechSynthesisVoice] {
        AVSpeechSynthesisVoice.speechVoices()
            .filter { $0.language.hasPrefix(Locale.current.language.languageCode?.identifier ?? "en") }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    var body: some View {
        Form {
            Section("Playback") {
                Picker("Voice", selection: voiceBinding) {
                    Text("System Default").tag(String?.none)
                    ForEach(voices, id: \.identifier) { voice in
                        Text(voice.name).tag(String?.some(voice.identifier))
                    }
                }
                Toggle(
                    "Automatically play next",
                    isOn: Binding(
                        get: { workspace.snapshot.preferences.automaticallyPlayNext },
                        set: workspace.updateAutomaticallyPlayNext
                    )
                )
            }

            Section("Storage") {
                LabeledContent("Library", value: "On this iPhone")
                LabeledContent("Documents", value: "\(workspace.snapshot.items.count)")
            }

            Section("About") {
                LabeledContent("Version", value: appVersion)
                Link(destination: URL(string: "https://github.com/hoangngochuong24947-gif/localread-ios")!) {
                    Label("Source Code", systemImage: "chevron.left.forwardslash.chevron.right")
                }
            }
        }
        .navigationTitle("Settings")
    }

    private var voiceBinding: Binding<String?> {
        Binding(
            get: { workspace.snapshot.preferences.voiceIdentifier },
            set: workspace.updateVoiceIdentifier
        )
    }

    private var appVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
    }
}
