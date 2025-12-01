import Foundation
import Combine

/// Manages all interactions with the Colima CLI
class ColimaManager: ObservableObject {
    @Published var currentStatus: ColimaStatus = .notInstalled
    @Published var availableProfiles: [ColimaProfile] = []
    @Published var selectedProfile: String = "default"
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    private var statusTimer: Timer?
    private var colimaPath: String
    private var startTime: Date?

    init() {
        self.colimaPath = Self.findColimaPath() ?? "/usr/local/bin/colima"
        setupStatusMonitoring()
    }

    func setColimaPath(_ path: String) {
        self.colimaPath = path
        Task {
            await refreshStatus()
        }
    }

    func start(profile: String? = nil) async {
        let profileToUse = profile ?? selectedProfile
        isLoading = true
        errorMessage = nil

        let result = await executeCommand(["start", "-p", profileToUse])

        if result.success {
            await MainActor.run {
                startTime = Date()
            }
            try? await Task.sleep(nanoseconds: 1_000_000_000)
            await refreshStatus()
        } else {
            errorMessage = result.error ?? "Failed to start Colima"
        }

        isLoading = false
    }

    func stop(profile: String? = nil) async {
        let profileToUse = profile ?? selectedProfile
        isLoading = true
        errorMessage = nil

        let result = await executeCommand(["stop", "-p", profileToUse])

        if result.success {
            await MainActor.run {
                startTime = nil
            }
            try? await Task.sleep(nanoseconds: 500_000_000)
            await refreshStatus()
        } else {
            errorMessage = result.error ?? "Failed to stop Colima"
        }

        isLoading = false
    }

    func restart(profile: String? = nil) async {
        let profileToUse = profile ?? selectedProfile
        await stop(profile: profileToUse)
        await start(profile: profileToUse)

        try? await Task.sleep(nanoseconds: 2_000_000_000)
        await refreshStatus()
    }

    func refreshStatus() async {
        guard FileManager.default.isExecutableFile(atPath: colimaPath) else {
            await MainActor.run {
                currentStatus = .notInstalled
            }
            return
        }

        await loadProfiles()

        let statusResult = await executeCommand(["status", "-p", selectedProfile])

        if statusResult.success {
            let jsonResult = await executeCommand(["status", "-p", selectedProfile, "-j"])
            let status = parseStatus(jsonResult.output ?? "", isRunning: true)

            let uptime = startTime?.timeIntervalSinceNow.magnitude

            await MainActor.run {
                currentStatus = ColimaStatus(
                    profile: status.profile,
                    resources: .unavailable,
                    isInstalled: true,
                    colimaPath: colimaPath,
                    uptime: uptime
                )
            }
        } else {
            // Command failed means Colima is stopped
            await MainActor.run {
                currentStatus = ColimaStatus(
                    profile: ColimaProfile(name: selectedProfile, state: .stopped),
                    resources: .unavailable,
                    isInstalled: true,
                    colimaPath: colimaPath,
                    uptime: nil
                )
            }
        }
    }

    private func setupStatusMonitoring() {
        statusTimer = Timer.scheduledTimer(withTimeInterval: 5.0, repeats: true) { [weak self] _ in
            Task {
                await self?.refreshStatus()
            }
        }

        Task {
            await refreshStatus()
        }
    }

    private static func findColimaPath() -> String? {
        let commonPaths = [
            "/opt/homebrew/bin/colima",
            "/usr/local/bin/colima",
            "/usr/bin/colima"
        ]

        for path in commonPaths {
            if FileManager.default.isExecutableFile(atPath: path) {
                return path
            }
        }

        let result = executeSync(command: "/usr/bin/which", arguments: ["colima"])
        if result.success, let path = result.output?.trimmingCharacters(in: .whitespacesAndNewlines), !path.isEmpty {
            return path
        }

        return nil
    }

    private func loadProfiles() async {
        let result = await executeCommand(["list", "-j"])

        guard result.success, let output = result.output else {
            await MainActor.run {
                availableProfiles = [ColimaProfile(name: "default")]
            }
            return
        }

        let profiles = parseProfiles(output)

        await MainActor.run {
            availableProfiles = profiles.isEmpty ? [ColimaProfile(name: "default")] : profiles
        }
    }

    private func getResourceStats() async -> ResourceStats {
        guard currentStatus.profile.state == .running else {
            return .unavailable
        }

        let (success, output, _) = await executeCommand(["ssh", "-p", selectedProfile, "--", "top -bn1 | head -n 5; free -m; df -h /"])

        guard success, let output = output else {
            return .unavailable
        }

        return parseResourceStats(output)
    }

    private func parseStatus(_ jsonOutput: String, isRunning: Bool) -> ColimaStatus {
        guard let data = jsonOutput.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            let profile = ColimaProfile(
                name: selectedProfile,
                state: isRunning ? .running : .stopped,
                arch: "",
                runtime: ""
            )
            return ColimaStatus(
                profile: profile,
                resources: .unavailable,
                isInstalled: true,
                colimaPath: colimaPath,
                uptime: nil
            )
        }

        let arch = json["arch"] as? String ?? ""
        let runtime = json["runtime"] as? String ?? ""

        let profile = ColimaProfile(
            name: selectedProfile,
            state: isRunning ? .running : .stopped,
            arch: arch,
            runtime: runtime
        )

        return ColimaStatus(
            profile: profile,
            resources: .unavailable,
            isInstalled: true,
            colimaPath: colimaPath,
            uptime: nil
        )
    }

    private func parseProfiles(_ jsonOutput: String) -> [ColimaProfile] {
        guard let data = jsonOutput.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]] else {
            return []
        }

        return json.compactMap { profileDict in
            guard let name = profileDict["name"] as? String else { return nil }

            let status = profileDict["status"] as? String ?? "stopped"
            let arch = profileDict["arch"] as? String ?? ""
            let runtime = profileDict["runtime"] as? String ?? ""

            let state: ColimaState = {
                switch status.lowercased() {
                case "running": return .running
                case "stopped": return .stopped
                default: return .unknown
                }
            }()

            return ColimaProfile(name: name, state: state, arch: arch, runtime: runtime)
        }
    }

    private func parseResourceStats(_ output: String) -> ResourceStats {
        var cpuUsage: Double = 0
        var memoryUsedGB: Double = 0
        var memoryTotalGB: Double = 0

        // Parse CPU usage from top output
        if let cpuLine = output.components(separatedBy: "\n").first(where: { $0.contains("Cpu") }) {
            // Extract CPU percentage
            let components = cpuLine.components(separatedBy: ",")
            if let usageStr = components.first?.components(separatedBy: " ").first(where: { $0.contains(".") }),
               let usage = Double(usageStr) {
                cpuUsage = usage
            }
        }

        // Parse memory from free output
        if let memLine = output.components(separatedBy: "\n").first(where: { $0.contains("Mem:") }) {
            let components = memLine.split(separator: " ").compactMap { String($0) }
            if components.count >= 3,
               let total = Double(components[1]),
               let used = Double(components[2]) {
                memoryTotalGB = total / 1024.0
                memoryUsedGB = used / 1024.0
            }
        }

        let memoryUsage = memoryTotalGB > 0 ? (memoryUsedGB / memoryTotalGB) * 100 : 0

        // Parse disk usage from df output
        var diskUsedGB: Double = 0
        var diskTotalGB: Double = 0

        if let diskLine = output.components(separatedBy: "\n").first(where: { $0.contains("/dev/") && $0.contains("/") }) {
            let components = diskLine.split(separator: " ").compactMap { String($0) }
            // df output: Filesystem Size Used Avail Use% Mounted
            if components.count >= 6 {
                // Parse size (e.g., "60G")
                if let sizeStr = components.dropFirst().first {
                    diskTotalGB = parseSize(sizeStr)
                }
                // Parse used (e.g., "20G")
                if let usedStr = components.dropFirst(2).first {
                    diskUsedGB = parseSize(usedStr)
                }
            }
        }

        return ResourceStats(
            cpuUsage: cpuUsage,
            memoryUsage: memoryUsage,
            memoryUsedGB: memoryUsedGB,
            memoryTotalGB: memoryTotalGB,
            diskUsedGB: diskUsedGB,
            diskTotalGB: diskTotalGB
        )
    }

    private func parseSize(_ sizeStr: String) -> Double {
        let str = sizeStr.uppercased()
        let numberStr = str.trimmingCharacters(in: CharacterSet.decimalDigits.inverted)
        guard let number = Double(numberStr) else { return 0 }

        if str.hasSuffix("G") {
            return number
        } else if str.hasSuffix("M") {
            return number / 1024.0
        } else if str.hasSuffix("T") {
            return number * 1024.0
        } else if str.hasSuffix("K") {
            return number / (1024.0 * 1024.0)
        }

        return number
    }

    private func executeCommand(_ arguments: [String]) async -> (success: Bool, output: String?, error: String?) {
        return await withCheckedContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                let result = Self.executeSync(command: self.colimaPath, arguments: arguments)
                continuation.resume(returning: result)
            }
        }
    }

    private static func executeSync(command: String, arguments: [String]) -> (success: Bool, output: String?, error: String?) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: command)
        process.arguments = arguments

        let outputPipe = Pipe()
        let errorPipe = Pipe()
        process.standardOutput = outputPipe
        process.standardError = errorPipe

        do {
            try process.run()
            process.waitUntilExit()

            let outputData = outputPipe.fileHandleForReading.readDataToEndOfFile()
            let errorData = errorPipe.fileHandleForReading.readDataToEndOfFile()

            let output = String(data: outputData, encoding: .utf8)
            let error = String(data: errorData, encoding: .utf8)

            return (process.terminationStatus == 0, output, error)
        } catch {
            return (false, nil, error.localizedDescription)
        }
    }

    deinit {
        statusTimer?.invalidate()
    }
}
