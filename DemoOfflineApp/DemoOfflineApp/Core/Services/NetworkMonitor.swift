import Combine
import Foundation
import Network

@MainActor
final class NetworkMonitor: ObservableObject {
    @Published private(set) var isOnline = true

    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "network-monitor")

    init() {
        monitor.pathUpdateHandler = { [weak self] path in
            let online = (path.status == .satisfied)
            Task { [weak self] in
                await self?.setOnlineStatus(online)
            }
        }
        monitor.start(queue: queue)
    }

    deinit { monitor.cancel() }

    private func setOnlineStatus(_ value: Bool) {
        isOnline = value
    }
}
