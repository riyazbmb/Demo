import Foundation

enum SyncState: String, Codable {
    case synced
    case pendingCreate
    case pendingUpdate
    case failed
}

struct Listing: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var details: String
    var price: Double
    var isFavorite: Bool
    var imagePath: String?
    var updatedAt: Date
    var syncState: SyncState
}

enum OperationType: String, Codable {
    case create
    case update
}

struct PendingOperation: Identifiable, Codable, Equatable {
    let id: UUID
    let listingID: UUID
    let type: OperationType
    let payload: Listing
    let updatedAt: Date
}

struct SyncStatus: Equatable {
    var queuedCount: Int
    var lastSyncAt: Date?
    var isSyncing: Bool
    var lastError: String?
}

enum MarketplaceError: Error, LocalizedError {
    case validation(String)

    var errorDescription: String? {
        switch self {
        case .validation(let message):
            return message
        }
    }
}
