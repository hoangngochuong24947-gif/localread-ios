import SwiftUI

@main
@MainActor
struct LocalReadApp: App {
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var workspace: ReadingWorkspace

    init() {
        let store = ReadingStore(fileURL: ReadingStore.defaultFileURL())
        _workspace = StateObject(wrappedValue: ReadingWorkspace(store: store, speech: SpeechController()))
    }

    var body: some Scene {
        WindowGroup {
            AppShellView(workspace: workspace)
                .task {
                    await workspace.load()
                    workspace.handlePendingIntent()
                }
                .onChange(of: scenePhase) { _, phase in
                    switch phase {
                    case .active:
                        workspace.handlePendingIntent()
                    case .background:
                        Task { await workspace.flush() }
                    default:
                        break
                    }
                }
        }
    }
}
