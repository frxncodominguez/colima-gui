import SwiftUI

struct SettingsView: View {
    @ObservedObject var colimaManager: ColimaManager
    @Environment(\.dismiss) var dismiss

    @State private var customPath: String = ""
    @State private var showingFilePicker = false

    var body: some View {
        VStack(spacing: 12) {
            // Title
            Text("Settings")
                .font(.title2)
                .bold()
                .padding(.top, 8)

            Divider()
                .padding(.horizontal, -16)

            // Colima Path Settings
            GroupBox("Colima Binary Path") {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Current: \(colimaManager.currentStatus.colimaPath ?? "Not set")")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                        .truncationMode(.middle)

                    HStack(spacing: 8) {
                        TextField("Custom path", text: $customPath)
                            .textFieldStyle(.roundedBorder)

                        Button("Browse") {
                            openFilePicker()
                        }
                        .buttonStyle(.bordered)
                    }

                    HStack(spacing: 8) {
                        Button("Auto-detect") {
                            autoDetectColima()
                        }
                        .buttonStyle(.bordered)

                        Spacer()

                        Button("Apply") {
                            if !customPath.isEmpty {
                                colimaManager.setColimaPath(customPath)
                            }
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(customPath.isEmpty)
                    }
                }
                .padding(8)
            }

            // About Section
            GroupBox("About") {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Version:")
                            .foregroundColor(.secondary)
                        Text(AppVersion.current)
                        Spacer()
                    }

                    HStack {
                        Text("Build:")
                            .foregroundColor(.secondary)
                        Text(AppVersion.build)
                        Spacer()
                    }

                    HStack {
                        Text("Status Refresh:")
                            .foregroundColor(.secondary)
                        Text("Every 5 seconds")
                        Spacer()
                    }

                    Divider()

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Created by Franco Dominguez")
                            .font(.callout)
                            .bold()

                        Link("github.com/frxncodominguez/colima-gui",
                             destination: URL(string: "https://github.com/frxncodominguez/colima-gui")!)
                            .font(.caption)
                    }
                }
                .padding(8)
            }

            Spacer()

            // Close Button
            HStack {
                Spacer()
                Button("Close") {
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .keyboardShortcut(.defaultAction)
            }
            .padding(.bottom, 8)
        }
        .padding(20)
        .frame(width: 480, height: 420)
        .onAppear {
            customPath = colimaManager.currentStatus.colimaPath ?? ""
        }
    }

    private func openFilePicker() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.message = "Select the Colima binary"

        if panel.runModal() == .OK {
            if let url = panel.url {
                customPath = url.path
            }
        }
    }

    private func autoDetectColima() {
        let possiblePaths = [
            "/opt/homebrew/bin/colima",
            "/usr/local/bin/colima",
            "/opt/local/bin/colima"
        ]

        for path in possiblePaths {
            if FileManager.default.isExecutableFile(atPath: path) {
                customPath = path
                colimaManager.setColimaPath(path)
                return
            }
        }

        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/which")
        process.arguments = ["colima"]

        let pipe = Pipe()
        process.standardOutput = pipe

        do {
            try process.run()
            process.waitUntilExit()

            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            if let output = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines),
               !output.isEmpty {
                customPath = output
                colimaManager.setColimaPath(output)
            }
        } catch {
            print("Failed to auto-detect: \(error)")
        }
    }
}
