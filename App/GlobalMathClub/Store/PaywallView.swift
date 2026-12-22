import StoreKit
import SwiftUI

/// Only reachable from Settings, which sits behind the parental gate (Guideline 1.3).
struct PaywallView: View {
    @Environment(StoreManager.self) private var store

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Home Practice Pro")
                        .font(.title2.bold())
                    Label("Unlimited daily Global Method puzzles", systemImage: "infinity")
                    Label("Singapore, Chinese & Western visual math tracks", systemImage: "globe")
                    Label("Up to 3 child profiles with Family Sharing", systemImage: "person.2.fill")
                    Label("No ads, ever", systemImage: "hand.raised.fill")
                }
                .padding(.vertical, 6)
                if store.isPro {
                    Label("Pro is active on this device. Thank you!", systemImage: "checkmark.seal.fill")
                        .foregroundStyle(Color.gmcGreen)
                }
            }

            if store.isLoading && store.products.isEmpty {
                Section { ProgressView() }
            } else if store.products.isEmpty {
                Section {
                    Text("Purchases are not available right now. Please try again later.")
                        .foregroundStyle(.secondary)
                }
            } else {
                if !store.subscriptions.isEmpty {
                    Section("Subscriptions") {
                        ForEach(store.subscriptions, id: \.id) { product in
                            productRow(product)
                        }
                    }
                }
                if !store.oneTimePurchases.isEmpty {
                    Section("One-time purchases") {
                        ForEach(store.oneTimePurchases, id: \.id) { product in
                            productRow(product)
                        }
                    }
                }
            }

            Section {
                Button("Restore Purchases") {
                    Task { await store.restore() }
                }
            } footer: {
                Text("Subscriptions renew automatically unless cancelled at least 24 hours before the end of the current period. You can manage or cancel them in your Apple Account settings.")
            }

            Section("Legal") {
                Link("Terms of Use", destination: AppLinks.terms)
                Link("Privacy Policy", destination: AppLinks.privacy)
            }
        }
        .navigationTitle("Global Math Club Pro")
        .task {
            if !store.hasLoaded { await store.load() }
        }
    }

    private func productRow(_ product: Product) -> some View {
        Button {
            Task { await store.purchase(product) }
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(product.displayName)
                        .font(.headline)
                    Text(product.description)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if store.purchasedIDs.contains(product.id) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Color.gmcGreen)
                } else {
                    Text(product.displayPrice)
                        .font(.headline)
                }
            }
        }
        .disabled(store.purchasedIDs.contains(product.id))
    }
}

enum AppLinks {
    static let support = URL(string: "https://www.wdr-uk.com/globalmathclub/support.html")!
    static let privacy = URL(string: "https://www.wdr-uk.com/globalmathclub/privacy.html")!
    /// Apple's standard licence agreement (EULA), which App Store Connect uses by default.
    static let terms = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!
}
