import SwiftUI

struct MenuBarView: View {
    @ObservedObject var colimaManager: ColimaManager
    @State private var showingSettings = false
    @State private var showingProfileSelector = false

    var body: some View {
        VStack(spacing: 0) {
            if !colimaManager.currentStatus.isInstalled {
                notInstalledView
            } else {
                headerView
                Divider()
                controlsView
                Divider()
                profilesSectionView
                Divider()
                bottomMenuView
            }
        }
        .frame(width: 320)
        .sheet(isPresented: $showingSettings) {
            SettingsView(colimaManager: colimaManager)
        }
    }

    private var notInstalledView: some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 32))
                .foregroundColor(.orange)

            Text("Colima Not Found")
                .font(.headline)

            Text("Install Colima using:\nbrew install colima")
                .font(.caption)
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)

            Button("Set Custom Path") {
                showingSettings = true
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }

    private var headerView: some View {
        VStack(spacing: 8) {
            HStack(spacing: 12) {
                // Status indicator with animation
                ZStack {
                    if colimaManager.currentStatus.profile.state == .running {
                        Circle()
                            .fill(Color.green.opacity(0.3))
                            .frame(width: 20, height: 20)
                            .scaleEffect(colimaManager.isLoading ? 1.0 : 1.3)
                            .animation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true), value: colimaManager.isLoading)
                    }

                    Circle()
                        .fill(statusColor)
                        .frame(width: 12, height: 12)
                }

                VStack(alignment: .leading, spacing: 2) {
                    // Profile name with dropdown indicator
                    HStack(spacing: 4) {
                        Text(colimaManager.currentStatus.profile.name)
                            .font(.system(size: 16, weight: .semibold))

                        if colimaManager.availableProfiles.count > 1 {
                            Image(systemName: "chevron.down")
                                .font(.system(size: 10))
                                .foregroundColor(.secondary)
                        }
                    }

                    // Status with uptime
                    HStack(spacing: 4) {
                        Text(colimaManager.currentStatus.profile.state.rawValue)
                            .font(.system(size: 13))
                            .foregroundColor(statusTextColor)

                        if let uptime = colimaManager.currentStatus.uptime,
                           colimaManager.currentStatus.profile.state == .running {
                            Text("•")
                                .foregroundColor(.secondary)
                            Text(formatUptime(uptime))
                                .font(.system(size: 13))
                                .foregroundColor(.secondary)
                        }
                    }
                }

                Spacer()

                if colimaManager.isLoading {
                    ProgressView()
                        .scaleEffect(0.7)
                }
            }

            // Runtime and arch info
            if !colimaManager.currentStatus.profile.runtime.isEmpty {
                HStack {
                    Label(colimaManager.currentStatus.profile.runtime, systemImage: "cube.box")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    if !colimaManager.currentStatus.profile.arch.isEmpty {
                        Text("•")
                            .foregroundColor(.secondary)
                        Text(colimaManager.currentStatus.profile.arch)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    Spacer()
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .contentShape(Rectangle())
        .onTapGesture {
            if colimaManager.availableProfiles.count > 1 {
                showingProfileSelector.toggle()
            }
        }
    }

    private var statusColor: Color {
        switch colimaManager.currentStatus.profile.state {
        case .running: return .green
        case .stopped: return .red
        case .starting, .stopping: return .orange
        case .unknown: return .gray
        }
    }

    private var statusTextColor: Color {
        switch colimaManager.currentStatus.profile.state {
        case .running: return .green
        case .stopped: return .secondary
        case .starting, .stopping: return .orange
        case .unknown: return .secondary
        }
    }

    private var controlsView: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                // Start button - prominent when stopped
                Button {
                    Task {
                        await colimaManager.start()
                    }
                } label: {
                    Label("Start", systemImage: "play.fill")
                        .frame(maxWidth: .infinity)
                        .frame(height: 36)
                }
                .buttonStyle(.borderedProminent)
                .tint(.green)
                .disabled(colimaManager.currentStatus.profile.state == .running || colimaManager.isLoading)
                .opacity(colimaManager.currentStatus.profile.state == .stopped ? 1.0 : 0.5)

                // Stop button - prominent when running
                Button {
                    Task {
                        await colimaManager.stop()
                    }
                } label: {
                    Label("Stop", systemImage: "stop.fill")
                        .frame(maxWidth: .infinity)
                        .frame(height: 36)
                }
                .buttonStyle(.bordered)
                .tint(.red)
                .disabled(colimaManager.currentStatus.profile.state != .running || colimaManager.isLoading)
            }

            HStack(spacing: 12) {
                // Restart button
                Button {
                    Task {
                        await colimaManager.restart()
                    }
                } label: {
                    Label("Restart", systemImage: "arrow.clockwise")
                        .frame(maxWidth: .infinity)
                        .frame(height: 36)
                }
                .buttonStyle(.bordered)
                .disabled(colimaManager.currentStatus.profile.state != .running || colimaManager.isLoading)

                // SSH/Terminal button
                Button {
                    openTerminal()
                } label: {
                    Label("Terminal", systemImage: "terminal")
                        .frame(maxWidth: .infinity)
                        .frame(height: 36)
                }
                .buttonStyle(.bordered)
                .disabled(colimaManager.currentStatus.profile.state != .running)
            }
        }
        .padding(.horizontal, 16)
        .padding(.horizontal, 16)
    }

    private var resourcesView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Resources")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.primary)

            if colimaManager.currentStatus.profile.state == .running {
                // CPU Gauge
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Image(systemName: "cpu")
                            .foregroundColor(.blue)
                            .frame(width: 20)
                        Text("CPU")
                            .font(.caption)
                        Spacer()
                        Text(String(format: "%.1f%%", colimaManager.currentStatus.resources.cpuUsage))
                            .font(.caption.monospacedDigit())
                            .foregroundColor(.secondary)
                    }

                    Gauge(value: colimaManager.currentStatus.resources.cpuUsage, in: 0...100) {
                        EmptyView()
                    }
                    .gaugeStyle(.linearCapacity)
                    .tint(cpuGaugeColor)
                }

                // Memory Gauge
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Image(systemName: "memorychip")
                            .foregroundColor(.purple)
                            .frame(width: 20)
                        Text("Memory")
                            .font(.caption)
                        Spacer()
                        Text(String(format: "%.1f / %.1f GB",
                                   colimaManager.currentStatus.resources.memoryUsedGB,
                                   colimaManager.currentStatus.resources.memoryTotalGB))
                            .font(.caption.monospacedDigit())
                            .foregroundColor(.secondary)
                    }

                    Gauge(value: colimaManager.currentStatus.resources.memoryUsage, in: 0...100) {
                        EmptyView()
                    }
                    .gaugeStyle(.linearCapacity)
                    .tint(memoryGaugeColor)
                }

                // Disk Gauge
                if colimaManager.currentStatus.resources.diskTotalGB > 0 {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Image(systemName: "internaldrive")
                                .foregroundColor(.orange)
                                .frame(width: 20)
                            Text("Disk")
                                .font(.caption)
                            Spacer()
                            Text(String(format: "%.1f / %.1f GB",
                                       colimaManager.currentStatus.resources.diskUsedGB,
                                       colimaManager.currentStatus.resources.diskTotalGB))
                                .font(.caption.monospacedDigit())
                                .foregroundColor(.secondary)
                        }

                        let diskUsagePercent = (colimaManager.currentStatus.resources.diskUsedGB / colimaManager.currentStatus.resources.diskTotalGB) * 100

                        Gauge(value: diskUsagePercent, in: 0...100) {
                            EmptyView()
                        }
                        .gaugeStyle(.linearCapacity)
                        .tint(diskGaugeColor)
                    }
                }
            } else {
                Text("Resources unavailable when stopped")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.vertical, 4)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private var cpuGaugeColor: Color {
        let usage = colimaManager.currentStatus.resources.cpuUsage
        if usage > 80 { return .red }
        if usage > 60 { return .orange }
        return .blue
    }

    private var memoryGaugeColor: Color {
        let usage = colimaManager.currentStatus.resources.memoryUsage
        if usage > 85 { return .red }
        if usage > 70 { return .orange }
        return .purple
    }

    private var diskGaugeColor: Color {
        let diskUsagePercent = colimaManager.currentStatus.resources.diskTotalGB > 0
            ? (colimaManager.currentStatus.resources.diskUsedGB / colimaManager.currentStatus.resources.diskTotalGB) * 100
            : 0
        if diskUsagePercent > 90 { return .red }
        if diskUsagePercent > 75 { return .orange }
        return .green
    }

    // MARK: - Profiles Section

    private var profilesSectionView: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Profiles")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.primary)

                Spacer()

                if colimaManager.availableProfiles.count > 1 || showingProfileSelector {
                    Button {
                        withAnimation {
                            showingProfileSelector.toggle()
                        }
                    } label: {
                        Image(systemName: showingProfileSelector ? "chevron.up" : "chevron.down")
                            .font(.system(size: 10))
                            .foregroundColor(.secondary)
                    }
                    .buttonStyle(.plain)
                }
            }

            if showingProfileSelector {
                VStack(spacing: 2) {
                    if colimaManager.availableProfiles.isEmpty {
                        Text("No profiles found")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.vertical, 4)
                    } else {
                        ForEach(colimaManager.availableProfiles) { profile in
                            Button {
                                colimaManager.selectedProfile = profile.name
                                Task {
                                    await colimaManager.refreshStatus()
                                }
                            } label: {
                                HStack(spacing: 8) {
                                    Circle()
                                        .fill(profile.state == .running ? Color.green : Color.gray)
                                        .frame(width: 6, height: 6)

                                    Text(profile.name)
                                        .font(.callout)

                                    Spacer()

                                    if profile.name == colimaManager.selectedProfile {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.caption)
                                            .foregroundColor(.accentColor)
                                    }
                                }
                                .contentShape(Rectangle())
                                .padding(.vertical, 6)
                                .padding(.horizontal, 8)
                                .background(
                                    profile.name == colimaManager.selectedProfile
                                        ? Color.accentColor.opacity(0.1)
                                        : Color.clear
                                )
                                .cornerRadius(6)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private var bottomMenuView: some View {
        VStack(spacing: 4) {
            Button {
                openConfig()
            } label: {
                HStack {
                    Image(systemName: "doc.text")
                    Text("Open Config")
                    Spacer()
                    Text(colimaManager.selectedProfile)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Image(systemName: "arrow.up.forward.square")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)

            Button {
                showingSettings = true
            } label: {
                HStack {
                    Image(systemName: "gear")
                    Text("Settings")
                    Spacer()
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)

            Divider()

            Button {
                NSApplication.shared.terminate(nil)
            } label: {
                HStack {
                    Image(systemName: "power")
                        .foregroundColor(.red)
                    Text("Quit Colima GUI")
                        .foregroundColor(.primary)
                    Spacer()
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)

            Text("(Colima will keep running)")
                .font(.caption2)
                .foregroundColor(.secondary)
                .padding(.bottom, 8)
        }
    }

    private func formatUptime(_ timeInterval: TimeInterval) -> String {
        let hours = Int(timeInterval) / 3600
        let minutes = (Int(timeInterval) % 3600) / 60

        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }

    private func openTerminal() {
        Task {
            let script = """
            tell application "Terminal"
                activate
                do script "colima ssh -p \(colimaManager.selectedProfile)"
            end tell
            """

            if let appleScript = NSAppleScript(source: script) {
                var error: NSDictionary?
                appleScript.executeAndReturnError(&error)
            }
        }
    }

    private func openConfig() {
        let configPath = "\(NSHomeDirectory())/.colima/\(colimaManager.selectedProfile)/colima.yaml"
        NSWorkspace.shared.open(URL(fileURLWithPath: configPath))
    }
}
