import AppKit

@MainActor
final class IslandController {

    private let windowManager: WindowManager
    let state: SmartIslandState

    private var trackingTimer: Timer?
    private var pendingHideTask: Task<Void, Never>?

    /// Prevents the island from reopening repeatedly
    /// while the cursor remains inside the notch trigger.
    private var notchTriggerArmed = true

    init(
        windowManager: WindowManager,
        state: SmartIslandState
    ) {
        self.windowManager = windowManager
        self.state = state
    }

    // MARK: - Start

    func start() {
        stop()

        let timer = Timer(
            timeInterval: 0.04,
            repeats: true
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.checkMousePosition()
            }
        }

        trackingTimer = timer

        RunLoop.main.add(
            timer,
            forMode: .common
        )

        checkMousePosition()
    }

    // MARK: - Stop

    func stop() {
        trackingTimer?.invalidate()
        trackingTimer = nil

        cancelPendingHide()
    }

    // MARK: - Mouse Tracking

    private func checkMousePosition() {
        guard let screen = screenContainingMouse() else {
            return
        }

        let mouseLocation = NSEvent.mouseLocation

        let isInsideTrigger = NotchGeometry.isInsideTrigger(
            mouseLocation,
            on: screen
        )

        let isIslandVisible = windowManager.isIslandVisible

        let isInsideIsland: Bool

        if let islandFrame = windowManager.currentFrame,
           isIslandVisible {
            isInsideIsland = islandFrame.contains(mouseLocation)
        } else {
            isInsideIsland = false
        }

        // Cursor has completely left the notch.
        // The trigger can now be used again.
        if !isInsideTrigger && !isIslandVisible {
            notchTriggerArmed = true
        }

        // Island is hidden and cursor enters notch.
        if !isIslandVisible {
            cancelPendingHide()

            if isInsideTrigger && notchTriggerArmed {
                notchTriggerArmed = false
                openIsland(on: screen)
            }

            return
        }

        // Keep the island open while cursor is inside
        // either the island or the notch trigger.
        if isInsideIsland || isInsideTrigger {
            cancelPendingHide()
            return
        }

        // Cursor has left both areas.
        scheduleHide()
    }

    // MARK: - Opening

    private func openIsland(on screen: NSScreen) {
        cancelPendingHide()

        windowManager.showIsland(on: screen)
        windowManager.showExpanded()
    }

    // MARK: - Closing

    private func scheduleHide() {
        guard pendingHideTask == nil else {
            return
        }

        pendingHideTask = Task { [weak self] in
            try? await Task.sleep(
                for: .milliseconds(140)
            )

            guard !Task.isCancelled else {
                return
            }

            await MainActor.run {
                guard let self else {
                    return
                }

                self.pendingHideTask = nil

                let mouseLocation = NSEvent.mouseLocation

                let insideIsland =
                    self.windowManager.currentFrame?.contains(mouseLocation)
                    ?? false

                let insideTrigger: Bool

                if let screen = self.screenContainingMouse() {
                    insideTrigger = NotchGeometry.isInsideTrigger(
                        mouseLocation,
                        on: screen
                    )
                } else {
                    insideTrigger = false
                }

                // Verify the cursor is still outside before hiding.
                guard !insideIsland && !insideTrigger else {
                    return
                }

                self.windowManager.hideIsland()
            }
        }
    }

    private func cancelPendingHide() {
        pendingHideTask?.cancel()
        pendingHideTask = nil
    }

    // MARK: - Screen Detection

    private func screenContainingMouse() -> NSScreen? {
        let mouseLocation = NSEvent.mouseLocation

        return NSScreen.screens.first {
            $0.frame.contains(mouseLocation)
        } ?? NSScreen.main
    }
}
