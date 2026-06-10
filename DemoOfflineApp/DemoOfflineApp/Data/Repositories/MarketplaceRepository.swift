import Foundation

actor MarketplaceRepository {
    private let localStore: LocalStore
    private var listings: [Listing] = []
    private var queue: [PendingOperation] = []

    init(localStore: LocalStore) {
        self.localStore = localStore
    }

    func bootstrap() async {
        listings = await localStore.loadListings()
        queue = await localStore.loadQueue()
        if listings.isEmpty {
            listings = seedListings()
            await localStore.saveListings(listings)
        }
    }

    func allListings() -> [Listing] {
        listings.sorted(by: sortRule)
    }

    func pendingQueue() -> [PendingOperation] { queue }

    func createListing(title: String, details: String, price: Double, imagePath: String?) async throws {
        try validate(title: title, details: details, price: price)
        let listing = Listing(
            id: UUID(),
            title: title,
            details: details,
            price: price,
            isFavorite: false,
            imagePath: imagePath,
            updatedAt: Date(),
            syncState: .pendingCreate
        )
        listings.append(listing)
        queue.append(PendingOperation(id: UUID(), listingID: listing.id, type: .create, payload: listing, updatedAt: listing.updatedAt))
        await persist()
    }

    func toggleFavorite(listingID: UUID) async {
        guard let idx = listings.firstIndex(where: { $0.id == listingID }) else { return }
        listings[idx].isFavorite.toggle()
        listings[idx].updatedAt = Date()
        listings[idx].syncState = .pendingUpdate
        queue.append(PendingOperation(id: UUID(), listingID: listingID, type: .update, payload: listings[idx], updatedAt: listings[idx].updatedAt))
        await persist()
    }

    func runSync(isOnline: Bool) async -> SyncStatus {
        guard isOnline else {
            return SyncStatus(queuedCount: queue.count, lastSyncAt: nil, isSyncing: false, lastError: "Offline")
        }
        guard !queue.isEmpty else {
            return SyncStatus(queuedCount: 0, lastSyncAt: Date(), isSyncing: false, lastError: nil)
        }

        var map = Dictionary(uniqueKeysWithValues: listings.map { ($0.id, $0) })
        for operation in queue {
            if var current = map[operation.listingID] {
                if operation.updatedAt >= current.updatedAt {
                    current = operation.payload
                    current.syncState = .synced
                    current.updatedAt = Date()
                    map[operation.listingID] = current
                }
            } else {
                var created = operation.payload
                created.syncState = .synced
                created.updatedAt = Date()
                map[operation.listingID] = created
            }
        }

        listings = Array(map.values)
        queue.removeAll()
        await persist()
        return SyncStatus(queuedCount: 0, lastSyncAt: Date(), isSyncing: false, lastError: nil)
    }

    private func validate(title: String, details: String, price: Double) throws {
        if title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            throw MarketplaceError.validation("Title is required.")
        }
        if details.count > 300 {
            throw MarketplaceError.validation("Description must be 300 characters or fewer.")
        }
        if !(0...100_000).contains(price) {
            throw MarketplaceError.validation("Price must be between 0 and 100000.")
        }
    }

    private func persist() async {
        await localStore.saveListings(listings)
        await localStore.saveQueue(queue)
    }

    private func sortRule(_ lhs: Listing, _ rhs: Listing) -> Bool {
        if lhs.isFavorite != rhs.isFavorite {
            return lhs.isFavorite && !rhs.isFavorite
        }
        return lhs.updatedAt > rhs.updatedAt
    }

    private func seedListings() -> [Listing] {
        (1...20).map { idx in
            Listing(
                id: UUID(),
                title: "Listing \(idx)",
                details: "Offline-ready product \(idx)",
                price: Double(idx) * 1.25,
                isFavorite: false,
                imagePath: nil,
                updatedAt: Date().addingTimeInterval(Double(-idx) * 60),
                syncState: .synced
            )
        }
    }
}
