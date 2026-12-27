import Shared
import SwiftUI

@main
struct OffshootApp: App {
    init() {
        KoinHelper.shared.start(config: AppConfigProvider.current)
    }

    var body: some Scene {
        WindowGroup {
            RootTabView()
        }
    }
}
