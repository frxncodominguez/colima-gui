import Foundation

/// Represents the current state of a Colima instance
enum ColimaState: String {
    case running = "Running"
    case stopped = "Stopped"
    case starting = "Starting"
    case stopping = "Stopping"
    case unknown = "Unknown"
}

/// Profile information for Colima
struct ColimaProfile: Identifiable, Hashable {
    let id: String
    let name: String
    let state: ColimaState
    let arch: String
    let runtime: String

    init(name: String, state: ColimaState = .unknown, arch: String = "", runtime: String = "") {
        self.id = name
        self.name = name
        self.state = state
        self.arch = arch
        self.runtime = runtime
    }
}

/// System resource usage statistics
struct ResourceStats {
    let cpuUsage: Double // Percentage 0-100
    let memoryUsage: Double // Percentage 0-100
    let memoryUsedGB: Double
    let memoryTotalGB: Double
    let diskUsedGB: Double
    let diskTotalGB: Double

    static let unavailable = ResourceStats(
        cpuUsage: 0,
        memoryUsage: 0,
        memoryUsedGB: 0,
        memoryTotalGB: 0,
        diskUsedGB: 0,
        diskTotalGB: 0
    )
}

/// Complete status of Colima instance
struct ColimaStatus {
    let profile: ColimaProfile
    let resources: ResourceStats
    let isInstalled: Bool
    let colimaPath: String?
    let uptime: TimeInterval? // Seconds since started

    static let notInstalled = ColimaStatus(
        profile: ColimaProfile(name: "default", state: .unknown),
        resources: .unavailable,
        isInstalled: false,
        colimaPath: nil,
        uptime: nil
    )
}
