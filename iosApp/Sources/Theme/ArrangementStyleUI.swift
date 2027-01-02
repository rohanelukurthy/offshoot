import Shared
import SwiftUI

extension ArrangementStyle {
    var displayName: String {
        switch self {
        case .pot:
            return "Pot"
        case .patch:
            return "Patch"
        case .corner:
            return "Corner"
        }
    }

    var descriptionText: String {
        switch self {
        case .pot:
            return "Single potted plant"
        case .patch:
            return "Flower bed or outdoor plot"
        case .corner:
            return "Green shelf, window, or nook"
        }
    }

    var symbolName: String {
        switch self {
        case .pot:
            return "leaf"
        case .patch:
            return "camera.macro"
        case .corner:
            return "square.grid.2x2"
        }
    }
}
