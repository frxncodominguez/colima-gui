# Contributing to Colima GUI

Thank you for your interest in contributing to Colima GUI! This document provides guidelines and instructions for contributing.

## Code of Conduct

Be respectful, inclusive, and professional in all interactions.

## How to Contribute

### Reporting Bugs

Before creating bug reports, please check existing issues. When creating a bug report, include:

- **Description**: Clear and descriptive title
- **Steps to Reproduce**: Detailed steps to reproduce the issue
- **Expected Behavior**: What you expected to happen
- **Actual Behavior**: What actually happened
- **Environment**:
  - macOS version
  - Colima version (`colima version`)
  - Swift version (`swift --version`)
- **Screenshots**: If applicable

### Suggesting Features

Feature requests are welcome! Please:

- Use a clear and descriptive title
- Provide a detailed description of the proposed feature
- Explain why this feature would be useful
- Include mockups or examples if applicable

### Pull Requests

1. **Fork the repository** and create your branch from `master`
   ```bash
   git checkout -b feature/my-new-feature
   ```

2. **Make your changes**
   - Follow the existing code style
   - Add comments for complex logic
   - Keep changes focused and atomic

3. **Test your changes**
   ```bash
   swift build
   swift run
   ```

4. **Commit your changes**
   - Use clear and meaningful commit messages
   - Reference issue numbers if applicable
   ```bash
   git commit -m "Add feature: description of feature"
   ```

5. **Push to your fork**
   ```bash
   git push origin feature/my-new-feature
   ```

6. **Open a Pull Request**
   - Provide a clear description of the changes
   - Reference any related issues
   - Include screenshots for UI changes

## Development Setup

### Prerequisites

- macOS 13.0 (Ventura) or later
- Xcode Command Line Tools
- Swift 5.9+
- Colima installed (for testing)

### Building

```bash
# Clone your fork
git clone https://github.com/YOUR_USERNAME/colima-gui.git
cd colima-gui

# Build
swift build

# Run in development mode
swift run
```

### Project Structure

```
colima-gui/
├── Sources/ColimaGUI/
│   ├── ColimaGUI.swift       # App entry point
│   ├── AppDelegate.swift      # Menu bar management
│   ├── ColimaManager.swift    # Colima CLI wrapper
│   ├── Models/
│   │   └── ColimaStatus.swift # Data models
│   └── Views/
│       ├── MenuBarView.swift  # Main menu UI
│       └── SettingsView.swift # Settings window
├── Package.swift              # Swift package config
└── README.md
```

## Code Style

- Use Swift naming conventions
- Add `// MARK: -` comments to organize code sections
- Keep functions focused and small
- Use meaningful variable and function names
- Add documentation comments for public APIs

## Testing

Before submitting:

1. Build succeeds without warnings
2. App launches and displays menu bar icon
3. Start/Stop/Restart functions work
4. Profile switching works
5. Settings can be opened and modified
6. No crashes or freezes

## Questions?

Feel free to open an issue for questions or join discussions!

## License

By contributing, you agree that your contributions will be licensed under the MIT License.
