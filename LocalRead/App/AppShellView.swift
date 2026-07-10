import SwiftUI

struct AppShellView: View {
    enum Tab: Hashable {
        case library
        case reading
        case settings
    }

    @ObservedObject var workspace: ReadingWorkspace
    @State private var selectedTab: Tab = .library

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                LibraryView(workspace: workspace) {
                    selectedTab = .reading
                }
            }
            .tabItem { Label("Library", systemImage: "books.vertical") }
            .tag(Tab.library)

            NavigationStack {
                NowReadingView(workspace: workspace)
            }
            .tabItem { Label("Now Reading", systemImage: "waveform") }
            .tag(Tab.reading)

            NavigationStack {
                SettingsView(workspace: workspace)
            }
            .tabItem { Label("Settings", systemImage: "gearshape") }
            .tag(Tab.settings)
        }
        .alert(
            "LocalRead",
            isPresented: Binding(
                get: { workspace.errorMessage != nil },
                set: { if !$0 { workspace.errorMessage = nil } }
            )
        ) {
            Button("OK", role: .cancel) { workspace.errorMessage = nil }
        } message: {
            Text(workspace.errorMessage ?? "")
        }
    }
}
