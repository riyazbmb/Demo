import Combine
import Foundation

@MainActor
final class AppContainer: ObservableObject {
    let marketplaceViewModel: MarketplaceViewModel

    private init(marketplaceViewModel: MarketplaceViewModel) {
        self.marketplaceViewModel = marketplaceViewModel
    }

    static func bootstrap() -> AppContainer {
        let localStore = LocalStore()
        let repository = MarketplaceRepository(localStore: localStore)
        let syncEngine = SyncEngine(repository: repository)
        let networkMonitor = NetworkMonitor()
        let imagePipeline = ImagePipeline()
        let uploadScheduler = UploadScheduler(syncEngine: syncEngine, networkMonitor: networkMonitor)
        let viewModel = MarketplaceViewModel(
            repository: repository,
            syncEngine: syncEngine,
            networkMonitor: networkMonitor,
            imagePipeline: imagePipeline,
            uploadScheduler: uploadScheduler
        )
        return AppContainer(marketplaceViewModel: viewModel)
    }
}
