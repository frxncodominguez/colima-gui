import Foundation

struct AppVersion {
    static let current: String = {
        if let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String {
            return version
        }
        return "0.1.0"
    }()

    static let build: String = {
        if let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String {
            return build
        }
        return "1"
    }()

    static let fullVersion: String = {
        return "\(current) (\(build))"
    }()
}
