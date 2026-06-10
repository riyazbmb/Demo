import Foundation
import SwiftUI
import UIKit

@MainActor
final class ImagePipeline {
    private let thumbCache = NSCache<NSString, UIImage>()

    init() {
        thumbCache.countLimit = 240
        thumbCache.totalCostLimit = 20 * 1024 * 1024
    }

    func thumbnail(path: String?, maxSide: CGFloat = 96) -> Image {
        guard let path else { return Image(systemName: "photo") }
        let thumbKey = NSString(string: "\(path)-\(Int(maxSide))")
        if let cached = thumbCache.object(forKey: thumbKey) {
            return Image(uiImage: cached)
        }
        guard let source = UIImage(contentsOfFile: path) else {
            return Image(systemName: "photo")
        }
        let target = scaledSize(for: source.size, maxSide: maxSide)
        let renderer = UIGraphicsImageRenderer(size: target)
        let thumb = renderer.image { _ in
            source.draw(in: CGRect(origin: .zero, size: target))
        }
        thumbCache.setObject(thumb, forKey: thumbKey, cost: thumb.memoryCost)
        return Image(uiImage: thumb)
    }

    func persistImage(_ image: UIImage) throws -> String {
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let dir = documents.appendingPathComponent("listing-images", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let path = dir.appendingPathComponent("\(UUID().uuidString).jpg")
        guard let data = image.jpegData(compressionQuality: 0.75) else {
            throw MarketplaceError.validation("Could not process selected image.")
        }
        try data.write(to: path, options: .atomic)
        return path.path
    }

    private func scaledSize(for original: CGSize, maxSide: CGFloat) -> CGSize {
        let maxDimension = max(original.width, original.height)
        guard maxDimension > maxSide else { return original }
        let scale = maxSide / maxDimension
        return CGSize(width: original.width * scale, height: original.height * scale)
    }
}

private extension UIImage {
    var memoryCost: Int { Int(size.width * size.height * scale * scale * 4) }
}
