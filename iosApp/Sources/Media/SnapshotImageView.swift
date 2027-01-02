import SwiftUI
import UIKit

private final class SandboxImageCache: @unchecked Sendable {
    static let shared = SandboxImageCache()
    private let cache: NSCache<NSString, UIImage> = {
        let store = NSCache<NSString, UIImage>()
        store.countLimit = 120
        return store
    }()

    func image(forPath path: String) -> UIImage? {
        cache.object(forKey: path as NSString)
    }

    func store(_ image: UIImage, forPath path: String) {
        cache.setObject(image, forKey: path as NSString)
    }
}

/// Loads local App Sandbox snapshot images off the main thread with in-memory caching.
struct SnapshotImageView<Placeholder: View>: View {
    let filePath: String?
    var contentMode: ContentMode = .fill
    @ViewBuilder let placeholder: () -> Placeholder

    @State private var loadedImage: UIImage?

    var body: some View {
        Group {
            if let loadedImage {
                Image(uiImage: loadedImage)
                    .resizable()
                    .aspectRatio(contentMode: contentMode)
            } else {
                placeholder()
            }
        }
        .task(id: filePath) {
            guard let filePath, !filePath.isEmpty else {
                loadedImage = nil
                return
            }
            if let cached = SandboxImageCache.shared.image(forPath: filePath) {
                loadedImage = cached
                return
            }
            let image = await Task.detached(priority: .userInitiated) {
                UIImage(contentsOfFile: filePath)
            }.value
            if let image {
                SandboxImageCache.shared.store(image, forPath: filePath)
            }
            loadedImage = image
        }
    }
}
