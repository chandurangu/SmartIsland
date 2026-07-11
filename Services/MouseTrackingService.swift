import AppKit
import Combine

final class MouseTrackingService: ObservableObject {

    @Published private(set) var isPointerInsideIsland = false

    private weak var panel: NSPanel?
    private var monitor: Any?
    private var timer: Timer?

    func attach(to panel: NSPanel) {
        self.panel = panel

        startMonitoring()
    }

    func stopMonitoring() {
        if let monitor {
            NSEvent.removeMonitor(monitor)
            self.monitor = nil
        }

        timer?.invalidate()
        timer = nil
    }

    private func startMonitoring() {
        stopMonitoring()

        monitor = NSEvent.addGlobalMonitorForEvents(
            matching: [.mouseMoved, .leftMouseDragged]
        ) { [weak self] _ in
            self?.updatePointerState()
        }

        timer = Timer.scheduledTimer(
            withTimeInterval: 0.08,
            repeats: true
        ) { [weak self] _ in
            self?.updatePointerState()
        }

        updatePointerState()
    }

    private func updatePointerState() {
        guard let panel else {
            return
        }

        let mouseLocation = NSEvent.mouseLocation
        let isInside = panel.frame.contains(mouseLocation)

        guard isInside != isPointerInsideIsland else {
            return
        }

        DispatchQueue.main.async {
            self.isPointerInsideIsland = isInside
        }
    }

    deinit {
        stopMonitoring()
    }
}
