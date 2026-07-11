import AppKit
import Combine

@MainActor
final class MouseTrackingService: ObservableObject {

    @Published private(set) var mouseLocation: CGPoint = .zero

    private var timerCancellable: AnyCancellable?

    func start() {
        stop()

        updateMouseLocation()

        timerCancellable = Timer
            .publish(
                every: 1.0 / 30.0,
                on: .main,
                in: .common
            )
            .autoconnect()
            .sink { [weak self] _ in
                self?.updateMouseLocation()
            }
    }

    func stop() {
        timerCancellable?.cancel()
        timerCancellable = nil
    }

    private func updateMouseLocation() {
        let newLocation = NSEvent.mouseLocation

        guard newLocation != mouseLocation else {
            return
        }

        mouseLocation = newLocation
    }
}
