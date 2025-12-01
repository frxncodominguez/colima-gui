# Colima GUI

A native macOS menu bar application for managing [Colima](https://github.com/abiosoft/colima) - the container runtime on macOS.

[![Build and Test](https://github.com/frxncodominguez/colima-gui/workflows/Build%20and%20Test/badge.svg)](https://github.com/frxncodominguez/colima-gui/actions)
[![Release](https://github.com/frxncodominguez/colima-gui/workflows/Release/badge.svg)](https://github.com/frxncodominguez/colima-gui/actions)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

**Colima GUI** provides a clean, intuitive interface to control your Colima instances without touching the terminal. Built with Swift and SwiftUI for macOS 13.0+.

![Colima GUI Screenshot](assets/screenshot.png)

## Features

- 🦙 **Menu Bar App** - Lightweight app that lives in your menu bar
- 🚀 **Quick Controls** - Start, stop, and restart Colima with one click
- 📊 **Status Monitoring** - Real-time status updates and uptime tracking
- 👤 **Profile Management** - Switch between multiple Colima profiles
- 🖥️ **Terminal Access** - Quick SSH access to running instances
- ⚙️ **Settings** - Auto-detect or set custom Colima path
- 📝 **Config Access** - Open and edit profile configurations

## Prerequisites

- macOS 13.0 (Ventura) or later
- Swift 5.9+ (install with: `xcode-select --install`)
- Colima (install with: `brew install colima`)

## Installation

### From Release (Recommended)

Download from [GitHub Releases](https://github.com/frxncodominguez/colima-gui/releases):

1. Download `ColimaGUI-{version}.dmg` or `.zip`
2. Open/extract and drag to Applications
3. Launch from Applications (right-click → Open on first launch)

### From Source

```bash
git clone https://github.com/frxncodominguez/colima-gui.git
cd colima-gui
make install  # Builds and installs to /Applications
```

Or just run without installing:
```bash
swift run
```

## Quick Start

1. Launch the app - a llama icon (🦙) appears in your menu bar
2. Click the icon to access controls
3. If Colima isn't detected, go to Settings → Auto-detect

### Basic Operations

- **Start/Stop/Restart** - One-click controls
- **Switch Profile** - Click profile name in the list
- **Terminal Access** - Click "Terminal" for SSH session
- **Open Config** - Edit your profile's `colima.yaml`
- **Settings** - Configure Colima path (auto-detect or manual)

## Development

### Build Commands

```bash
make run        # Run in debug mode
make build      # Build release
make app        # Create .app bundle
make install    # Install to /Applications
make clean      # Clean build artifacts
```

### VS Code Tasks

Press ⌘+Shift+B to access build tasks:
- Build ColimaGUI (debug/release)
- Run ColimaGUI
- Create App Bundle
- Clean Build

### Project Structure

```
Sources/ColimaGUI/
├── ColimaGUI.swift       # Main entry point
├── AppDelegate.swift     # Menu bar integration
├── ColimaManager.swift   # Colima CLI wrapper
├── AppVersion.swift      # Version from Info.plist
├── Models/
│   └── ColimaStatus.swift
└── Views/
    ├── MenuBarView.swift
    └── SettingsView.swift
```

### How It Works

- **Status Updates**: Polls `colima status` every 5 seconds
- **Commands**: Executes `colima start/stop/restart -p <profile>`
- **Profile List**: Uses `colima list` to enumerate profiles
- **Detection**: Searches common paths for Colima binary

## CI/CD & Releases

### Creating a Release

1. Update version: `make set-version VERSION=1.0.0`
2. Update [CHANGELOG.md](CHANGELOG.md)
3. Commit and push: `git commit -am "chore: bump version to 1.0.0" && git push`
4. Tag release: `git tag v1.0.0 && git push origin v1.0.0`

GitHub Actions will automatically build and create a release with DMG/ZIP files.

### GitHub Workflows

- **Build & Test** - Runs on push/PR to main
- **Release** - Triggers on version tags (v*)
- **Code Quality** - Validates code on push/PR

## Troubleshooting

**Colima Not Found**: Settings → Auto-detect or set path manually  
**Common Paths**: `/opt/homebrew/bin/colima` (Apple Silicon) or `/usr/local/bin/colima` (Intel)  
**Build Issues**: Run `make clean && make build`  
**Permission Issues**: Run `chmod +x $(which colima)`

## Contributing

Contributions welcome! See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

1. Fork and create a feature branch
2. Make your changes with tests
3. Submit a pull request to `main`

## License

MIT License - see [LICENSE](LICENSE) for details.

## Credits

Built with Swift and SwiftUI by [@frxncodominguez](https://github.com/frxncodominguez)  
Manages [Colima](https://github.com/abiosoft/colima) by Abiola Ibrahim

---

⭐️ Star the repo if you find it useful!
