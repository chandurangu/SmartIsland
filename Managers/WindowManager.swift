import AppKit
import SwiftUI
import QuartzCore

@MainActor
final class WindowManager {

    private let state: SmartIslandState

    private(set) var window: IslandPanel?
    private(set) var activeScreen: NSScreen?
    var currentFrame: NSRect? {
        window?.frame
    }

    init(state: SmartIslandState) {
        self.state = state
    }

    func showIsland() {
        if let window {
            window.orderFrontRegardless()
            return
        }

        guard let screen = NSScreen.main else {
            return
        }

        activeScreen = screen

        let hostingController = NSHostingController(
            rootView: IslandRootView(
                state: state
            )
        )

        let islandWindow = IslandPanel(
            contentRect: NotchGeometry.hiddenFrame(on: screen),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )

        islandWindow.contentViewController = hostingController
        islandWindow.contentView?.needsDisplay = true
        islandWindow.displayIfNeeded()
        islandWindow.backgroundColor = .clear
        islandWindow.isOpaque = false
        islandWindow.hasShadow = false
        islandWindow.level = .statusBar

        islandWindow.collectionBehavior = [
            .canJoinAllSpaces,
            .fullScreenAuxiliary,
            .stationary
        ]

        islandWindow.isFloatingPanel = true
        islandWindow.hidesOnDeactivate = false
        islandWindow.becomesKeyOnlyIfNeeded = true
        islandWindow.isMovable = false
        islandWindow.isMovableByWindowBackground = false

        islandWindow.orderFrontRegardless()

        window = islandWindow
    }

    func showCompact() {
        guard let screen = resolvedScreen() else {
            return
        }

        animateWindow(
            to: NotchGeometry.compactFrame(on: screen)
        )
    }

    func showExpanded() {
        guard let screen = resolvedScreen() else {
            return
        }

        animateWindow(
            to: NotchGeometry.expandedFrame(on: screen)
        )
    }

    func hideIsland() {
        guard let screen = resolvedScreen() else {
            return
        }

        animateWindow(
            to: NotchGeometry.hiddenFrame(on: screen)
        )
    }

    private func resolvedScreen() -> NSScreen? {
        if let activeScreen {
            return activeScreen
        }

        guard let screen = NSScreen.main else {
            return nil
        }

        activeScreen = screen
        return screen
    }

    private func animateWindow(to targetFrame: NSRect) {
        guard let window else {
            return
        }

        NSAnimationContext.runAnimationGroup { context in
            context.duration = Interaction.animationDuration
            context.timingFunction = CAMediaTimingFunction(
                name: .easeInEaseOut
            )

            window.animator().setFrame(
                targetFrame,
                display: true
            )
        }
    }
}
