import AppKit
import Combine

@MainActor
final class IslandController {

    private let windowManager: WindowManager
    let state: SmartIslandState

    private var mouseSubscription: AnyCancellable?
    private var hideTask: Task<Void, Never>?

    init(
        windowManager: WindowManager,
        state: SmartIslandState
    ) {
        self.windowManager = windowManager
        self.state = state
    }

    func start() {
        mouseSubscription = state.mouse.$mouseLocation
            .removeDuplicates()
            .sink { [weak self] location in
                self?.handleMouseMovement(at: location)
            }

        state.mouse.start()
    }

    func stop() {
        hideTask?.cancel()
        hideTask = nil

        mouseSubscription?.cancel()
        mouseSubscription = nil

        state.mouse.stop()
    }

    private func handleMouseMovement(at location: CGPoint) {
        guard let screen = windowManager.activeScreen ?? NSScreen.main else {
            return
        }

        let insideTrigger = NotchGeometry.isInsideMagneticTrigger(
            mouseLocation: location,
            on: screen
        )

        switch state.visibility.visibility {

        case .hidden:
            if insideTrigger {
                cancelPendingHide()

                windowManager.showExpanded()
                state.visibility.showExpanded()
            }

        case .compact, .expanded:
            guard let islandFrame = windowManager.currentFrame else {
                return
            }

            let insideIsland = NotchGeometry.isInsideIsland(
                mouseLocation: location,
                islandFrame: islandFrame
            )

            if insideTrigger || insideIsland {
                cancelPendingHide()
            } else {
                scheduleHide()
            }
        }
    }

    private func scheduleHide() {
        guard hideTask == nil else {
            return
        }

        hideTask = Task { [weak self] in
            let delay = UInt64(
                Interaction.hideDelay * 1_000_000_000
            )

            try? await Task.sleep(nanoseconds: delay)

            guard !Task.isCancelled else {
                return
            }

            self?.windowManager.hideIsland()
            self?.state.visibility.hide()
            self?.hideTask = nil
        }
    }

    private func cancelPendingHide() {
        hideTask?.cancel()
        hideTask = nil
    }
}
