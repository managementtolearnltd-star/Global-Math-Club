import SwiftUI

/// Parent and teacher settings. Sits behind the parental gate, so the outside links and purchases here are gated.
struct SettingsView: View {
    @Environment(AppState.self) private var appState
    @Environment(StoreManager.self) private var store
    @Environment(\.openURL) private var openURL
    @State private var confirmDelete = false
    @State private var deleted = false
    /// `-gmcOpenPaywall YES` opens the Pro screen straight away (used by the screenshot script).
    @State private var showPaywall = UserDefaults.standard.bool(forKey: "gmcOpenPaywall")

    var body: some View {
        NavigationStack {
            List {
                Section {
                    NavigationLink {
                        PaywallView()
                    } label: {
                        Label {
                            VStack(alignment: .leading) {
                                Text("Global Math Club Pro")
                                if store.isPro {
                                    Text("Active").font(.footnote).foregroundStyle(Color.gmcGreen)
                                } else {
                                    Text("\(appState.freePracticeRemaining()) free practice puzzles left today")
                                        .font(.footnote)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        } icon: {
                            Image(systemName: "star.fill").foregroundStyle(Color.gmcAmber)
                        }
                    }
                }

                Section {
                    Button {
                        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                    } label: {
                        Label("Change the app language", systemImage: "globe")
                    }
                } header: {
                    Text("Language")
                } footer: {
                    Text("Global Math Club speaks English, Portuguese, Spanish and French. It follows your device language, and you can choose a different one for this app in Settings.")
                }

                Section("Help & legal") {
                    Link(destination: AppLinks.support) {
                        Label("Support", systemImage: "questionmark.circle")
                    }
                    Link(destination: AppLinks.privacy) {
                        Label("Privacy Policy", systemImage: "hand.raised")
                    }
                    Link(destination: AppLinks.terms) {
                        Label("Terms of Use", systemImage: "doc.text")
                    }
                }

                Section {
                    Button(role: .destructive) {
                        confirmDelete = true
                    } label: {
                        Label("Delete Account & Data", systemImage: "trash")
                    }
                } header: {
                    Text("Account")
                } footer: {
                    if deleted {
                        Text("All data has been deleted from this device.")
                    } else {
                        Text("Removes the nickname, club, progress and shields stored by Global Math Club. Subscriptions are managed by Apple and are not cancelled by this.")
                    }
                }

                Section {
                    LabeledContent("Version", value: Bundle.main.appVersion)
                }
            }
            .navigationTitle("Settings")
            .navigationDestination(isPresented: $showPaywall) { PaywallView() }
            .confirmationDialog("Delete all data?", isPresented: $confirmDelete, titleVisibility: .visible) {
                Button("Delete Account & Data", role: .destructive) {
                    appState.deleteAllData()
                    deleted = true
                }
            } message: {
                Text("This can't be undone.")
            }
        }
    }
}

extension Bundle {
    var appVersion: String {
        let version = infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }
}
