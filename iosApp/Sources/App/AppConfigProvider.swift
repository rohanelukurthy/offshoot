import Foundation
import Shared

enum AppConfigProvider {
    static var current: AppConfig {
        let info = Bundle.main.infoDictionary ?? [:]
        let apiBaseUrl =
            (info["OffshootApiBaseUrl"] as? String)
            ?? "https://api.dev.offshoot.example"
        let environmentName =
            (info["OffshootEnvironmentName"] as? String)
            ?? "Debug"
        let isDebug =
            ((info["OffshootIsDebugBuild"] as? String)?.uppercased() == "YES")

        return AppConfig(
            apiBaseUrl: apiBaseUrl,
            environmentName: environmentName,
            isDebug: isDebug
        )
    }
}
