import Combine
import Foundation

@MainActor
final class SyncEngine: ObservableObject {
    @Published private(set) var status = SyncStatus(queuedCount: 0, lastSyncAt: nil, isSyncing: false, lastError: nil)

    private let repository: MarketplaceRepository

    init(repository: MarketplaceRepository) {
        self.repository = repository
    }

    func refreshQueueCount() async {
        status.queuedCount = await repository.pendingQueue().count
    }

    func syncNow(isOnline: Bool) async {
        status.isSyncing = true
        status.queuedCount = await repository.pendingQueue().count
        status = await repository.runSync(isOnline: isOnline)
    }
}
