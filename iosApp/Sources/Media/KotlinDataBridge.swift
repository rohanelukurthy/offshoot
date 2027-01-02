import Foundation
import Shared

extension Data {
    func toKotlinByteArray() -> KotlinByteArray {
        PhotoStorage_iosKt.toByteArray(self)
    }
}
