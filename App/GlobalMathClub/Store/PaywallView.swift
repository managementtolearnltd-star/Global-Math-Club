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
            } else if store.products.isEmpty && Self.showsSampleProducts {
                sampleProductSections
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

    /// DEBUG only: `-gmcSampleProducts YES` fills the list with the real names and prices, so the
    /// simulator (which can't reach the App Store) can take the App Review screenshot.
    static var showsSampleProducts: Bool {
        #if DEBUG
        return UserDefaults.standard.bool(forKey: "gmcSampleProducts")
        #else
        return false
        #endif
    }

    @ViewBuilder private var sampleProductSections: some View {
        Section("Subscriptions") {
            sampleRow("Home Practice Pro Monthly", "Unlimited daily Global Method puzzles, step-by-step walkthroughs and up to 3 child profiles. 7-day free trial.", "$11.99")
            sampleRow("Home Practice Pro Annual", "Save 37% with annual billing. Full access to Singapore, Chinese & Western visual math tracks. 14-day free trial.", "$89.99")
        }
        Section("One-time purchases") {
            sampleRow("Seasonal Olympiad Pass", "Entry for one student into the upcoming International Relay, with a printable certificate.", "$12.99")
            sampleRow("Summer Bridge 6-Week Bootcamp", "A 6-week summer mastery track for rising Grade 3 to 6 students.", "$49.99")
        }
    }

    private func sampleRow(_ name: String, _ detail: String, _ price: String) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(verbatim: name).font(.headline)
                Text(verbatim: detail).font(.footnote).foregroundStyle(.secondary)
            }
            Spacer()
            Text(verbatim: price).font(.headline).foregroundStyle(Color.accentColor)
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
