import AppKit

@MainActor
final class IslandController {

    private let windowManager: WindowManager
    let state: SmartIslandState

    private var trackingTimer: Timer?
    private var hideTask: Task<Void, Never>?

    // Opens only once until the cursor leaves the notch trigger.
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
        stopTrackingTimer()

        let timer = Timer(
            timeInterval: 0.06,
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
        cancelPendingHide()
        stopTrackingTimer()
        state.mouse.stopMonitoring()
    }

    private func stopTrackingTimer() {
        trackingTimer?.invalidate()
        trackingTimer = nil
    }

    // MARK: - Mouse Tracking

    private func checkMousePosition() {
        guard let screen =
                windowManager.activeScreen
                ?? NSScreen.main
        else {
            return
        }

        let mouseLocation = NSEvent.mouseLocation

        let insideTrigger =
            NotchGeometry.isInsideMagneticTrigger(
                mouseLocation: mouseLocation,
                on: screen
            )

        let insideIsland: Bool

        if let islandFrame = windowManager.currentFrame {
            insideIsland =
                NotchGeometry.isInsideIsland(
                    mouseLocation: mouseLocation,
                    islandFrame: islandFrame
                )
        } else {
            insideIsland = false
        }

        // Re-arm only after leaving the notch area.
        if !insideTrigger {
            notchTriggerArmed = true
        }

        switch state.visibility.visibility {

        case .hidden:
            if insideTrigger && notchTriggerArmed {
                notchTriggerArmed = false
                openIsland()
            }

        case .compact, .expanded:
            // The trigger OR the island keeps it open.
            if insideTrigger || insideIsland {
                cancelPendingHide()
            } else {
                scheduleHide()
            }
        }
    }

    // MARK: - Open

    private func openIsland() {
        cancelPendingHide()

        windowManager.showExpanded()
        state.visibility.showExpanded()
    }

    // MARK: - Hide

    private func scheduleHide() {
        guard hideTask == nil else {
            return
        }

        hideTask = Task { [weak self] in
            guard let self else {
                return
            }

            let nanoseconds = UInt64(
                Interaction.hideDelay
                * 1_000_000_000
            )

            try? await Task.sleep(
                nanoseconds: nanoseconds
            )

            guard !Task.isCancelled else {
                return
            }

            guard let screen =
                    self.windowManager.activeScreen
                    ?? NSScreen.main
            else {
                self.hideTask = nil
                return
            }

            let mouseLocation = NSEvent.mouseLocation

            let stillInsideTrigger =
                NotchGeometry.isInsideMagneticTrigger(
                    mouseLocation: mouseLocation,
                    on: screen
                )

            let stillInsideIsland: Bool

            if let islandFrame =
                    self.windowManager.currentFrame {
                stillInsideIsland =
                    NotchGeometry.isInsideIsland(
                        mouseLocation: mouseLocation,
                        islandFrame: islandFrame
                    )
            } else {
                stillInsideIsland = false
            }

            // Do not hide while the cursor is in either area.
            guard !stillInsideTrigger,
                  !stillInsideIsland
            else {
                self.hideTask = nil
                return
            }

            self.windowManager.hideIsland()
            self.state.visibility.hide()
            self.hideTask = nil
        }
    }

    private func cancelPendingHide() {
        hideTask?.cancel()
        hideTask = nil
    }
}
