import XCTest
@testable import DemoOfflineApp

@MainActor
final class DemoOfflineAppTests: XCTestCase {
    func testCreateListingQueuesOperation() async throws {
        let repo = MarketplaceRepository(localStore: LocalStore())
        try await repo.createListing(title: "Chair", details: "Wood", price: 25, imagePath: nil)
        let queue = await repo.pendingQueue()
        XCTAssertEqual(queue.count, 1)
        XCTAssertEqual(queue.first?.type, .create)
    }

    func testOfflineSyncKeepsQueue() async throws {
        let repo = MarketplaceRepository(localStore: LocalStore())
        try await repo.createListing(title: "Lamp", details: "Desk lamp", price: 10, imagePath: nil)
        let status = await repo.runSync(isOnline: false)
        XCTAssertEqual(status.queuedCount, 1)
    }

    func testOnlineSyncClearsQueue() async throws {
        let repo = MarketplaceRepository(localStore: LocalStore())
        try await repo.createListing(title: "Book", details: "New", price: 5, imagePath: nil)
        let status = await repo.runSync(isOnline: true)
        let queue = await repo.pendingQueue()
        XCTAssertEqual(status.queuedCount, 0)
        XCTAssertTrue(queue.isEmpty)
    }
}
