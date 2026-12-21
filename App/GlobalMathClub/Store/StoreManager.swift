import Foundation
import Observation
import StoreKit

/// StoreKit 2 wrapper for the products in 04_InApp_Purchases_and_Pricing/IAP_and_Licensing_Setup.json.
@MainActor
@Observable
final class StoreManager {
    static let monthlyID = "com.globalmathclub.pro.monthly"
    static let annualID = "com.globalmathclub.pro.annual"
    static let olympiadPassID = "com.globalmathclub.olympiad.pass"
    static let summerBootcampID = "com.globalmathclub.summer.bootcamp"
    static let productIDs = [monthlyID, annualID, olympiadPassID, summerBootcampID]

    private(set) var products: [Product] = []
    private(set) var purchasedIDs: Set<String> = []
    private(set) var isLoading = false
    private(set) var hasLoaded = false
    var lastError: String?

    @ObservationIgnored private var updatesTask: Task<Void, Never>?

    init() {
        updatesTask = Task { [weak self] in
            for await result in Transaction.updates {
                if case .verified(let transaction) = result {
                    await transaction.finish()
                    await self?.refreshEntitlements()
                }
            }
        }
    }

    var isPro: Bool {
        purchasedIDs.contains(Self.monthlyID) || purchasedIDs.contains(Self.annualID)
    }

    var subscriptions: [Product] {
        products.filter { $0.type == .autoRenewable }
    }

    var oneTimePurchases: [Product] {
        products.filter { $0.type != .autoRenewable }
    }

    func load() async {
        guard !isLoading else { return }
        isLoading = true
        defer {
            isLoading = false
            hasLoaded = true
        }
        do {
            products = try await Product.products(for: Self.productIDs).sorted { $0.price < $1.price }
        } catch {
            lastError = error.localizedDescription
        }
        await refreshEntitlements()
    }

    func refreshEntitlements() async {
        var ids = Set<String>()
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result, transaction.revocationDate == nil {
                ids.insert(transaction.productID)
            }
        }
        purchasedIDs = ids
    }

    func purchase(_ product: Product) async {
        do {
            let result = try await product.purchase()
            if case .success(let verification) = result, case .verified(let transaction) = verification {
                await transaction.finish()
                await refreshEntitlements()
            }
        } catch {
            lastError = error.localizedDescription
        }
    }

    func restore() async {
        do {
            try await AppStore.sync()
        } catch {
            lastError = error.localizedDescription
        }
        await refreshEntitlements()
    }
}
