import SwiftUI

struct RootView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        NavigationStack {
            List {
                NavigationLink("Library") { LibraryView() }
                NavigationLink("Login") { LoginView() }
            }
            .navigationTitle("Write App")
        }
    }
}

#Preview {
    RootView().environmentObject(AppState())
}
