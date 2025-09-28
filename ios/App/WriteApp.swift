import SwiftUI

@main
struct WriteApp: App {
    @StateObject private var appState = AppState()
    private let authService: AuthService
    @StateObject private var libraryStore = LibraryStore()

    init() {
        let api = APIClient(baseURL: AppEnvironment.baseURL)
        self.authService = AuthService(api: api)
    }

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(appState)
                .environmentObject(authService)
                .environmentObject(libraryStore)
        }
    }
}

final class AppState: ObservableObject {
    @Published var isAuthenticated: Bool = false
    @Published var selectedTab: Int = 0
}
