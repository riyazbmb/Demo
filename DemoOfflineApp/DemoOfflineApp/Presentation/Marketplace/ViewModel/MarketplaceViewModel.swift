import Combine
import Foundation
import SwiftUI
import UIKit

@MainActor
final class MarketplaceViewModel: ObservableObject {
    @Published private(set) var listings: [Listing] = []
    @Published private(set) var syncStatus = SyncStatus(queuedCount: 0, lastSyncAt: nil, isSyncing: false, lastError: nil)
    @Published var titleInput = ""
    @Published var detailsInput = ""
    @Published var priceInput = ""
    @Published var selectedImage: UIImage?
    @Published var errorMessage: String?

    let imagePipeline: ImagePipeline
    private let repository: MarketplaceRepository
    private let syncEngine: SyncEngine
    private let networkMonitor: NetworkMonitor
    private let uploadScheduler: UploadScheduler

    init(repository: MarketplaceRepository, syncEngine: SyncEngine, networkMonitor: NetworkMonitor, imagePipeline: ImagePipeline, uploadScheduler: UploadScheduler) {
        self.repository = repository
        self.syncEngine = syncEngine
        self.networkMonitor = networkMonitor
        self.imagePipeline = imagePipeline
        self.uploadScheduler = uploadScheduler
    }

    var onlineText: String { networkMonitor.isOnline ? "Online" : "Offline" }

    func onAppear() {
        Task {
            await repository.bootstrap()
            listings = await repository.allListings()
            await syncEngine.refreshQueueCount()
            syncStatus = syncEngine.status
            uploadScheduler.start()
        }
    }

    func toggleFavorite(id: UUID) {
        Task {
            await repository.toggleFavorite(listingID: id)
            await refresh()
        }
    }

    func createListing() {
        Task {
            do {
                let imagePath = try selectedImage.map { try imagePipeline.persistImage($0) }
                try await repository.createListing(
                    title: titleInput,
                    details: detailsInput,
                    price: Double(priceInput) ?? -1,
                    imagePath: imagePath
                )
                titleInput = ""
                detailsInput = ""
                priceInput = ""
                selectedImage = nil
                await refresh()
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    func syncNow() {
        Task {
            await syncEngine.syncNow(isOnline: networkMonitor.isOnline)
            syncStatus = syncEngine.status
            listings = await repository.allListings()
        }
    }

    private func refresh() async {
        listings = await repository.allListings()
        await syncEngine.refreshQueueCount()
        syncStatus = syncEngine.status
    }
}
