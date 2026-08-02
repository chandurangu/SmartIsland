import AppKit
import SwiftUI

@MainActor
final class WindowManager {

    private let state: SmartIslandState

    private(set) var window: IslandPanel?
    private(set) var activeScreen: NSScreen?

    private var animationGeneration = 0

    var currentFrame: NSRect? {
        window?.frame
    }

    var isIslandVisible: Bool {
        guard let window else {
            return false
        }

        return window.isVisible &&
               window.alphaValue > 0.01 &&
               state.visibility.visibility != .hidden
    }

    init(state: SmartIslandState) {
        self.state = state
    }

    // MARK: - Create / Show Window

    func showIsland(on screen: NSScreen? = nil) {
        animationGeneration += 1

        let targetScreen = screen ?? resolvedScreen()
        activeScreen = targetScreen

        if let window {
            window.alphaValue = 1

            if !window.isVisible {
                window.orderFrontRegardless()
            }

            return
        }

        let hostingController = NSHostingController(
            rootView: IslandRootView(state: state)
        )

        let islandWindow = IslandPanel(
            contentRect: NotchGeometry.hiddenFrame(on: targetScreen),
            styleMask: [
                .borderless,
                .nonactivatingPanel
            ],
            backing: .buffered,
            defer: false
        )

        islandWindow.contentViewController = hostingController

        islandWindow.level = .statusBar

        islandWindow.collectionBehavior = [
            .canJoinAllSpaces,
            .stationary,
            .fullScreenAuxiliary
        ]

        islandWindow.isOpaque = false
        islandWindow.backgroundColor = .clear
        islandWindow.hasShadow = false
        islandWindow.hidesOnDeactivate = false
        islandWindow.ignoresMouseEvents = false
        islandWindow.acceptsMouseMovedEvents = true
        islandWindow.alphaValue = 1

        window = islandWindow

        islandWindow.orderFrontRegardless()
    }

    // MARK: - Expanded

    func showExpanded() {
        guard let window else {
            return
        }

        let screen = activeScreen ?? resolvedScreen()

        animationGeneration += 1

        window.alphaValue = 1
        state.visibility.visibility = .compact

        DispatchQueue.main.async {

            self.state.visibility.visibility = .expanded
        }
        
        print(state.visibility.visibility)
        window.orderFrontRegardless()
        print("After:", state.visibility.visibility)

        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.20
            context.timingFunction = CAMediaTimingFunction(
                name: .easeOut
            )

            window.animator().setFrame(
                NotchGeometry.expandedFrame(on: screen),
                display: true
            )
        } completionHandler: { [weak window] in
            
            guard let window else {
                return
            }

            window.alphaValue = 1
        }
    }

    // MARK: - Compact

    func showCompact() {
        guard let window else {
            return
        }

        let screen = activeScreen ?? resolvedScreen()

        animationGeneration += 1

        state.visibility.visibility = .compact

        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.18
            context.timingFunction = CAMediaTimingFunction(
                name: .easeOut
            )

            window.animator().setFrame(
                NotchGeometry.compactFrame(on: screen),
                display: true
            )
        }
    }

    // MARK: - Hide

    func hideIsland() {
        guard let window,
              window.isVisible else {
            state.visibility.visibility = .hidden
            return
        }

        animationGeneration += 1

        let screen = activeScreen ?? resolvedScreen()

        state.visibility.visibility = .hidden

        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.14
            context.timingFunction = CAMediaTimingFunction(
                name: .easeIn
            )

            window.animator().setFrame(
                NotchGeometry.hiddenFrame(on: screen),
                display: true
            )

            window.animator().alphaValue = 0
        } completionHandler: { [weak window] in
            
            guard let window else {
                return
            }

            window.orderOut(nil)
            window.alphaValue = 1
        }
    }

    // MARK: - Screen

    private func resolvedScreen() -> NSScreen {
        let mouseLocation = NSEvent.mouseLocation

        return NSScreen.screens.first {
            $0.frame.contains(mouseLocation)
        } ?? NSScreen.main
        ?? NSScreen.screens[0]
    }
}
