import Foundation
import StoreKit

@MainActor
final class SubscriptionService: ObservableObject {

    static let shared = SubscriptionService()

    @Published var products: [Product] = []
    @Published var isPremium: Bool = false
    @Published var isLoading: Bool = false

    // Product IDs — must match App Store Connect
    enum ProductID {
        static let monthly = "br.com.iara.premium.monthly"
        static let annual = "br.com.iara.premium.annual"
    }

    private var updateListenerTask: Task<Void, Error>?

    private init() {
        updateListenerTask = listenForTransactions()
        Task { await loadProducts() }
        Task { await checkSubscriptionStatus() }
    }

    deinit {
        updateListenerTask?.cancel()
    }

    // MARK: - Load Products

    func loadProducts() async {
        isLoading = true
        do {
            let storeProducts = try await Product.products(for: [ProductID.monthly, ProductID.annual])
            products = storeProducts.sorted { $0.price < $1.price }
        } catch {
            print("[SubscriptionService] Failed to load products: \(error)")
        }
        isLoading = false
    }

    // MARK: - Purchase

    func purchase(_ product: Product) async throws -> Bool {
        let result = try await product.purchase()

        switch result {
        case .success(let verification):
            let transaction = try checkVerified(verification)
            await updatePremiumStatus(transaction: transaction)
            await transaction.finish()
            return true

        case .userCancelled:
            return false

        case .pending:
            return false

        @unknown default:
            return false
        }
    }

    // MARK: - Restore

    func restore() async {
        isLoading = true
        do {
            try await AppStore.sync()
            await checkSubscriptionStatus()
        } catch {
            print("[SubscriptionService] Restore failed: \(error)")
        }
        isLoading = false
    }

    // MARK: - Status Check

    func checkSubscriptionStatus() async {
        for await result in Transaction.currentEntitlements {
            guard let transaction = try? checkVerified(result) else { continue }
            await updatePremiumStatus(transaction: transaction)
        }
    }

    private func updatePremiumStatus(transaction: Transaction) async {
        if transaction.productType == .autoRenewable {
            if let expiration = transaction.expirationDate, expiration > Date() {
                isPremium = true
            } else if transaction.revocationDate == nil {
                isPremium = true
            } else {
                isPremium = false
            }
        }
    }

    // MARK: - Transaction Listener

    private func listenForTransactions() -> Task<Void, Error> {
        Task.detached {
            for await result in Transaction.updates {
                guard let transaction = try? self.checkVerified(result) else { continue }
                await self.updatePremiumStatus(transaction: transaction)
                await transaction.finish()
            }
        }
    }

    // MARK: - Helpers

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw SubscriptionError.failedVerification
        case .verified(let safe):
            return safe
        }
    }

    // MARK: - Formatted Prices

    var monthlyProduct: Product? {
        products.first { $0.id == ProductID.monthly }
    }

    var annualProduct: Product? {
        products.first { $0.id == ProductID.annual }
    }

    var monthlyPriceString: String {
        monthlyProduct?.displayPrice ?? "R$ 17,90"
    }

    var annualPriceString: String {
        annualProduct?.displayPrice ?? "R$ 79,90"
    }

    var annualMonthlyCost: String {
        guard let annual = annualProduct else { return "R$ 6,65" }
        let monthlyCost = annual.price / 12
        return annual.priceFormatStyle.format(monthlyCost)
    }

    enum SubscriptionError: Error {
        case failedVerification
        case productNotFound
    }
}
