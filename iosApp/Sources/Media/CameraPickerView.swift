import AVFoundation
import SwiftUI
import UIKit

enum CameraAvailability: Equatable {
    case ready
    case permissionDenied
    case hardwareUnavailable
}

@MainActor
enum CameraAccess {
    static func checkAvailability() async -> CameraAvailability {
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else {
            return .hardwareUnavailable
        }

        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            return .ready
        case .notDetermined:
            let granted = await AVCaptureDevice.requestAccess(for: .video)
            return granted ? .ready : .permissionDenied
        case .denied, .restricted:
            return .permissionDenied
        @unknown default:
            return .permissionDenied
        }
    }

    static func openAppSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }
}

struct CameraPickerView: UIViewControllerRepresentable {
    let onImageCaptured: (Data) -> Void
    let onCancel: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onImageCaptured: onImageCaptured, onCancel: onCancel)
    }

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.cameraCaptureMode = .photo
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    final class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        private let onImageCaptured: (Data) -> Void
        private let onCancel: () -> Void

        init(
            onImageCaptured: @escaping (Data) -> Void,
            onCancel: @escaping () -> Void
        ) {
            self.onImageCaptured = onImageCaptured
            self.onCancel = onCancel
        }

        func imagePickerController(
            _ picker: UIImagePickerController,
            didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
        ) {
            if let image = info[.originalImage] as? UIImage,
                let jpegData = image.normalizedJpegData(compressionQuality: 0.88)
            {
                onImageCaptured(jpegData)
            } else {
                onCancel()
            }
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            onCancel()
        }
    }
}

extension UIImage {
    /// Ensures camera photos are oriented upright before saving as JPEG bytes.
    func normalizedJpegData(compressionQuality: CGFloat = 0.88) -> Data? {
        if imageOrientation == .up {
            return jpegData(compressionQuality: compressionQuality)
        }
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = scale
        let renderer = UIGraphicsImageRenderer(size: size, format: format)
        let upright = renderer.image { _ in
            draw(in: CGRect(origin: .zero, size: size))
        }
        return upright.jpegData(compressionQuality: compressionQuality)
    }
}
