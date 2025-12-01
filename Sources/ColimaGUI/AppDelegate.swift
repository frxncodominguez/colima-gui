import SwiftUI
import AppKit

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem!
    var popover: NSPopover!
    var colimaManager: ColimaManager!

    func applicationDidFinishLaunching(_ notification: Notification) {
        colimaManager = ColimaManager()

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        if let button = statusItem.button {
            updateStatusBarIcon()
            button.action = #selector(togglePopover)
            button.target = self
        }

        popover = NSPopover()
        popover.contentSize = NSSize(width: 280, height: 500)
        popover.behavior = .transient
        popover.contentViewController = NSHostingController(
            rootView: MenuBarView(colimaManager: colimaManager)
        )

        colimaManager.$currentStatus
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.updateStatusBarIcon()
            }
            .store(in: &cancellables)
    }

    private var cancellables: Set<AnyCancellable> = []

    @objc func togglePopover() {
        if let button = statusItem.button {
            if popover.isShown {
                popover.performClose(nil)
            } else {
                popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            }
        }
    }

    private func updateStatusBarIcon() {
        guard let button = statusItem.button else { return }

        let icon = createVicunaIcon()
        button.image = icon
        button.image?.isTemplate = false
    }

    private func createVicunaIcon() -> NSImage {
        let size = NSSize(width: 22, height: 22)
        let image = NSImage(size: size)

        image.lockFocus()

        let vicunaText = "🦙"
        let attrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 16),
        ]

        let textSize = (vicunaText as NSString).size(withAttributes: attrs)
        let textRect = NSRect(
            x: (size.width - textSize.width) / 2,
            y: (size.height - textSize.height) / 2,
            width: textSize.width,
            height: textSize.height
        )

        (vicunaText as NSString).draw(in: textRect, withAttributes: attrs)

        let statusColor: NSColor
        switch colimaManager.currentStatus.profile.state {
        case .running:
            statusColor = .systemGreen
        case .stopped:
            statusColor = .systemRed
        case .starting, .stopping:
            statusColor = .systemOrange
        case .unknown:
            statusColor = .systemGray
        }

        let dotSize: CGFloat = 6
        let dotRect = NSRect(
            x: size.width - dotSize - 2,
            y: 2,
            width: dotSize,
            height: dotSize
        )

        let dotPath = NSBezierPath(ovalIn: dotRect)
        statusColor.setFill()
        dotPath.fill()

        image.unlockFocus()

        return image
    }
}

import Combine
