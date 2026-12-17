import Foundation

/// 版本号统一从工程配置读取，避免界面文案与 project.yml 脱节。
enum AppVersion {
    static var short: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.1.0"
    }
}
