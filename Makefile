.PHONY: build run clean app install dev check version release

# Build the executable
build:
	swift build -c release

# Run in debug mode
run:
	swift run

# Clean build artifacts
clean:
	swift package clean
	rm -rf .build build

# Create a macOS .app bundle
app: build
	@echo "Creating ColimaGUI.app bundle..."
	@mkdir -p build/ColimaGUI.app/Contents/MacOS
	@mkdir -p build/ColimaGUI.app/Contents/Resources
	@cp .build/release/ColimaGUI build/ColimaGUI.app/Contents/MacOS/
	@cp Info.plist build/ColimaGUI.app/Contents/
	@if [ -f Resources/AppIcon.icns ]; then \
		cp Resources/AppIcon.icns build/ColimaGUI.app/Contents/Resources/; \
	fi
	@chmod +x build/ColimaGUI.app/Contents/MacOS/ColimaGUI
	@echo "App bundle created at: build/ColimaGUI.app"
	@echo "You can run it with: open build/ColimaGUI.app"

# Install to /Applications
install: app
	@echo "Installing to /Applications..."
	@cp -r build/ColimaGUI.app /Applications/
	@echo "Installed! Launch from /Applications/ColimaGUI.app"

# Development - build and run
dev:
	swift run

# Check for Swift and dependencies
check:
	@echo "Checking Swift installation..."
	@swift --version
	@echo ""
	@echo "Checking for Colima..."
	@which colima || echo "Colima not found. Install with: brew install colima"

# Show current version from Info.plist
version:
	@/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" Info.plist

# Set version in Info.plist
set-version:
	@if [ -z "$(VERSION)" ]; then \
		echo "Usage: make set-version VERSION=0.1.0"; \
		exit 1; \
	fi
	@/usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString $(VERSION)" Info.plist
	@/usr/libexec/PlistBuddy -c "Set :CFBundleVersion $(VERSION)" Info.plist
	@echo "Version set to $(VERSION)"

# Create a release (for local testing)
release: clean
	@if [ -z "$(VERSION)" ]; then \
		echo "Usage: make release VERSION=0.1.0"; \
		exit 1; \
	fi
	@make set-version VERSION=$(VERSION)
	@make app
	@echo "Creating release archive..."
	@cd build && zip -r ../ColimaGUI-$(VERSION).zip ColimaGUI.app
	@shasum -a 256 ColimaGUI-$(VERSION).zip > ColimaGUI-$(VERSION).zip.sha256
	@echo "Release created: ColimaGUI-$(VERSION).zip"
	@echo "SHA256: $$(cat ColimaGUI-$(VERSION).zip.sha256)"
