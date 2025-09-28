import SwiftUI

struct BackupView: View {
    @State private var progress: Double = 0
    @State private var isBackingUp = false

    var body: some View {
        VStack(spacing: 16) {
            ProgressView(value: progress)
            HStack {
                Button("Backup Now") { isBackingUp = true }
                Button("Restore") {}
            }
        }
        .padding()
        .navigationTitle("Backup")
    }
}

#Preview { NavigationStack { BackupView() } }
