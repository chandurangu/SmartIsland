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

    // MARK: - Show Island

    func showIsland() {

        if let window {
            state.mouse.attach(to: window)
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
            contentRect: NotchGeometry.hiddenFrame(
                on: screen
            ),
            styleMask: [
                .borderless,
                .nonactivatingPanel
            ],
            backing: .buffered,
            defer: false
        )

        // MARK: Content

        islandWindow.contentViewController =
            hostingController

        islandWindow.contentView?.wantsLayer = true
        islandWindow.contentView?.needsDisplay = true

        islandWindow.displayIfNeeded()

        // MARK: Appearance

        islandWindow.backgroundColor = .clear
        islandWindow.isOpaque = false
        islandWindow.hasShadow = false

        // MARK: Window Behaviour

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

        // Allows the SwiftUI content to receive clicks.
        islandWindow.ignoresMouseEvents = false

        // Keep the panel available without activating the app.
        islandWindow.canHide = false

        // Store the window before attaching tracking.
        window = islandWindow

        // Track the actual panel frame instead of relying
        // only on SwiftUI hover areas.
        state.mouse.attach(
            to: islandWindow
        )

        islandWindow.orderFrontRegardless()
    }

    // MARK: - Visibility States

    func showCompact() {
        guard let screen = resolvedScreen() else {
            return
        }

        animateWindow(
            to: NotchGeometry.compactFrame(
                on: screen
            )
        )
    }

    func showExpanded() {
        guard let screen = resolvedScreen() else {
            return
        }

        animateWindow(
            to: NotchGeometry.expandedFrame(
                on: screen
            )
        )
    }

    func hideIsland() {
        guard let screen = resolvedScreen() else {
            return
        }

        animateWindow(
            to: NotchGeometry.hiddenFrame(
                on: screen
            )
        )
    }

    // MARK: - Screen Resolution

    private func resolvedScreen() -> NSScreen? {

        if let window,
           let screen = window.screen {
            activeScreen = screen
            return screen
        }

        if let activeScreen {
            return activeScreen
        }

        guard let screen = NSScreen.main else {
            return nil
        }

        activeScreen = screen
        return screen
    }

    // MARK: - Window Animation

    private func animateWindow(
        to targetFrame: NSRect
    ) {
        guard let window else {
            return
        }

        NSAnimationContext.runAnimationGroup { context in

            context.duration =
                Interaction.animationDuration

            context.timingFunction =
                CAMediaTimingFunction(
                    name: .easeInEaseOut
                )

            context.allowsImplicitAnimation = true

            window.animator().setFrame(
                targetFrame,
                display: true
            )
        } completionHandler: { [weak self] in
            guard let self else {
                return
            }

            // Immediately refresh mouse tracking after the
            // panel changes between hidden, compact and expanded.
            self.state.mouse.attach(
                to: window
            )
        }
    }

    // MARK: - Cleanup

    func closeIsland() {

        state.mouse.stopMonitoring()

        window?.orderOut(nil)
        window?.close()

        window = nil
        activeScreen = nil
    }
}
