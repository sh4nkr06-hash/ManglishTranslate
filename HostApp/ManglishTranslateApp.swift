import SwiftUI

@main
struct ManglishTranslateApp: App {
    var body: some Scene {
        WindowGroup {
            SettingsView()
        }
    }
}

private let appGroupID = "group.com.example.manglishtranslate"
private let endpointKey = "translationEndpoint"

struct SettingsView: View {
    @State private var endpoint = UserDefaults(suiteName: appGroupID)?
        .string(forKey: endpointKey) ?? ""
    @State private var saved = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Translation server") {
                    TextField("https://your-server.example", text: $endpoint)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    Button("Save server URL") {
                        UserDefaults(suiteName: appGroupID)?
                            .set(endpoint.trimmingCharacters(in: .whitespacesAndNewlines),
                                 forKey: endpointKey)
                        saved = true
                    }
                    .disabled(endpoint.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    if saved {
                        Label("Saved", systemImage: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                    }
                }
                Section("Enable keyboard") {
                    Text("Open Settings → General → Keyboard → Keyboards → Add New Keyboard → ManglishKeyboard.")
                    Text("Enable Allow Full Access so the keyboard can contact your translation server.")
                }
                Section("How to use") {
                    Text("In Instagram, switch to ManglishKeyboard using the globe key. Type a sentence and finish it with ., ? or !. The keyboard will request an English translation. You can also tap Translate.")
                    Text("This keyboard only translates text typed through its own input buffer. Review translations before sending.")
                }
            }
            .navigationTitle("Manglish Translate")
        }
    }
}
