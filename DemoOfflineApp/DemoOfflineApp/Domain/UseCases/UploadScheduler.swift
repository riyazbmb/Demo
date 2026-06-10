import Foundation
import UIKit

@MainActor
final class UploadScheduler {
    private let syncEngine: SyncEngine
    private let networkMonitor: NetworkMonitor
    private var syncTask: Task<Void, Never>?

    init(syncEngine: SyncEngine, networkMonitor: NetworkMonitor) {
        self.syncEngine = syncEngine
        self.networkMonitor = networkMonitor
    }

    func start() {
        syncTask?.cancel()
        syncTask = Task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(2))
                if networkMonitor.isOnline {
                    await runBackgroundSync()
                }
            }
        }
    }

    private func runBackgroundSync() async {
        var bgTask: UIBackgroundTaskIdentifier = .invalid
        bgTask = UIApplication.shared.beginBackgroundTask(withName: "marketplace-sync") {
            UIApplication.shared.endBackgroundTask(bgTask)
            bgTask = .invalid
        }
        await syncEngine.syncNow(isOnline: networkMonitor.isOnline)
        if bgTask != .invalid {
            UIApplication.shared.endBackgroundTask(bgTask)
        }
    }
}
