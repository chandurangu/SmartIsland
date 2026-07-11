import Foundation
import Combine

@MainActor
final class LiveMediaState: ObservableObject {

    static let shared = LiveMediaState()

    @Published private(set) var title = "Nothing Playing"
    @Published private(set) var artist = "Play something from your Mac"
    @Published private(set) var appName = ""
    @Published private(set) var isPlaying = false

    @Published private(set) var position: Double = 0
    @Published private(set) var duration: Double = 0

    private let service = LiveMediaService()
    private var timer: Timer?
    private var isRefreshing = false

    private init() {
        // Temporarily disabled to test island animation.
    }

    deinit {
        timer?.invalidate()
    }

    // MARK: - Monitoring

    func startMonitoring() {
        timer?.invalidate()

        refresh()

        let timer = Timer(
            timeInterval: 1.5,
            repeats: true
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.refresh()
            }
        }

        self.timer = timer

        RunLoop.main.add(
            timer,
            forMode: .common
        )
    }

    // MARK: - Refresh

    func refresh() {
        guard !isRefreshing else {
            return
        }

        isRefreshing = true

        service.fetchCurrentMedia { [weak self] result in
            guard let self else {
                return
            }

            Task { @MainActor in
                self.apply(result)
                self.isRefreshing = false
            }
        }
    }

    private func apply(
        _ media: LiveMediaInfo
    ) {
        title = media.title
        artist = media.artist
        appName = media.appName
        isPlaying = media.isPlaying
        position = media.position
        duration = media.duration
    }

    // MARK: - Derived Values

    var hasMedia: Bool {
        title != "Nothing Playing"
    }

    var progress: Double {
        guard duration > 0 else {
            return 0
        }

        return min(
            max(position / duration, 0),
            1
        )
    }
}
