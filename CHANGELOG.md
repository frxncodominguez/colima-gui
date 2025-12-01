# Changelog

All notable changes to Colima GUI will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.0] - 2025-11-30

### Added
- Initial release of Colima GUI
- Menu bar integration with llama icon
- Start/Stop/Restart controls for Colima instances
- Real-time status monitoring (running/stopped)
- Uptime tracking for running instances
- Multiple profile support with visual switcher
- Profile creation via Terminal integration
- Settings window with auto-detect and custom path configuration
- Terminal/SSH access button
- Quick access to colima.yaml configuration files
- Auto-detection of Colima installation
- Status indicator with color coding:
  - Green: Running
  - Red: Stopped
  - Orange: Starting/Stopping
  - Gray: Unknown
- Collapsible profiles section
- Clean, native macOS design following SwiftUI patterns
- VS Code development support (no Xcode required)

### Technical Details
- Built with Swift 5.9+ and SwiftUI
- Supports macOS 13.0 (Ventura) and later
- Uses Swift Package Manager for dependency management
- Status updates every 5 seconds
- AppleScript integration for Terminal commands

## [Unreleased]

### Planned Features
- System notifications for state changes
- Container list view
- Quick access to logs
- Homebrew distribution
- Custom app icon
- Keyboard shortcuts
- Launch at login option
- Dark/Light mode optimization
- Performance improvements

---

[0.1.0]: https://github.com/frxncodominguez/colima-gui/releases/tag/v0.1.0
