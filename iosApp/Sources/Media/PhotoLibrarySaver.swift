import Photos
import UIKit

/// Best-effort mirror to the user's iOS Photos library when "Also save to Photos" is enabled.
/// Sandbox storage remains the source of truth; declining Photos access never blocks saving.
enum PhotoLibrarySaver {
    static func saveCopyIfAuthorized(jpegData: Data) async {
        let status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        guard status == .authorized || status == .limited else { return }

        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            PHPhotoLibrary.shared().performChanges {
                let request = PHAssetCreationRequest.forAsset()
                request.addResource(with: .photo, data: jpegData, options: nil)
            } completionHandler: { _, _ in
                continuation.resume()
            }
        }
    }
}
