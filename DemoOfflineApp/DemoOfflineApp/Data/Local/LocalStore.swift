import Foundation

actor LocalStore {
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    private let listingsURL: URL
    private let queueURL: URL

    init(fileManager: FileManager = .default) {
        let support = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let base = support.appendingPathComponent("MarketplaceData", isDirectory: true)
        try? fileManager.createDirectory(at: base, withIntermediateDirectories: true)
        listingsURL = base.appendingPathComponent("listings.json")
        queueURL = base.appendingPathComponent("pending-queue.json")
        encoder.dateEncodingStrategy = .iso8601
        decoder.dateDecodingStrategy = .iso8601
    }

    func loadListings() async -> [Listing] { await load([Listing].self, from: listingsURL) ?? [] }
    func saveListings(_ listings: [Listing]) async { await save(listings, to: listingsURL) }
    func loadQueue() async -> [PendingOperation] { await load([PendingOperation].self, from: queueURL) ?? [] }
    func saveQueue(_ queue: [PendingOperation]) async { await save(queue, to: queueURL) }

    private func load<T: Decodable>(_ type: T.Type, from url: URL) async -> T? {
        do {
            let data = try Data(contentsOf: url)
            return try decoder.decode(type, from: data)
        } catch {
            return nil
        }
    }

    private func save<T: Encodable>(_ value: T, to url: URL) async {
        do {
            let data = try encoder.encode(value)
            try data.write(to: url, options: .atomic)
        } catch {}
    }
}
