import SwiftUI

struct MainTabView: View {
    @EnvironmentObject private var appState: AppState
    var body: some View {
        TabView(selection: $appState.selectedTab) {
            NavigationStack { LibraryView() }
                .tabItem { Label("Library", systemImage: "books.vertical") }
                .tag(0)
            NavigationStack { SearchView() }
                .tabItem { Label("Search", systemImage: "magnifyingglass") }
                .tag(1)
            NavigationStack { BackupView() }
                .tabItem { Label("Backup", systemImage: "tray.and.arrow.up") }
                .tag(2)
            NavigationStack { SettingsView() }
                .tabItem { Label("Settings", systemImage: "gear") }
                .tag(3)
        }
    }
}

#Preview {
    MainTabView().environmentObject(AppState())
}
