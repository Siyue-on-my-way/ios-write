import SwiftUI

struct SettingsView: View {
    @AppStorage("editor.fontSize") private var fontSize: Double = 16
    @AppStorage("editor.lineSpacing") private var lineSpacing: Double = 4
    @AppStorage("editor.preview") private var preview: Bool = true

    var body: some View {
        Form {
            Section("Editor") {
                Stepper("Font Size: \(Int(fontSize))", value: $fontSize, in: 12...28)
                Stepper("Line Spacing: \(Int(lineSpacing))", value: $lineSpacing, in: 0...12)
                Toggle("Markdown Preview", isOn: $preview)
            }
            Section("About") {
                Text("WriteApp v0.1.0")
            }
        }
        .navigationTitle("Settings")
    }
}

#Preview { NavigationStack { SettingsView() } }
