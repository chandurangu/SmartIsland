import Foundation
import Combine

@MainActor
final class LiveMediaState: ObservableObject {

    static let shared = LiveMediaState()

    // MARK: - Published Media

    @Published private(set) var title =
        "Nothing Playing"

    @Published private(set) var artist =
        "Play something from your Mac"

    @Published private(set) var appName = ""

    @Published private(set) var bundleIdentifier = ""

    @Published private(set) var source: MediaSource = .none

    @Published private(set) var isPlaying = false

    @Published private(set) var position: Double = 0
    @Published private(set) var duration: Double = 0
    @Published private(set) var artworkURL = ""

    // MARK: - Service

    private let service = LiveMediaService()

    private var metadataTimer: Timer?
    private var progressTimer: Timer?

    private var isRefreshing = false
    private var isMonitoring = false

    private var ignorePlaybackStateUntil =
        Date.distantPast

    private init() {}

    deinit {
        metadataTimer?.invalidate()
        progressTimer?.invalidate()
    }

    // MARK: - Monitoring

    func startMonitoring() {

        guard !isMonitoring else {
            return
        }

        isMonitoring = true

        // Fetch once when monitoring starts.
        refresh()

        // Metadata does not need aggressive polling.
        let metadataTimer = Timer(
            timeInterval: 3.0,
            repeats: true
        ) { [weak self] _ in

            Task { @MainActor [weak self] in
                self?.refresh()
            }
        }

        self.metadataTimer = metadataTimer

        RunLoop.main.add(
            metadataTimer,
            forMode: .common
        )

        // Local progress animation only.
        let progressTimer = Timer(
            timeInterval: 0.25,
            repeats: true
        ) { [weak self] _ in

            Task { @MainActor [weak self] in
                self?.advanceProgress()
            }
        }

        self.progressTimer = progressTimer

        RunLoop.main.add(
            progressTimer,
            forMode: .common
        )
    }

    func stopMonitoring() {

        metadataTimer?.invalidate()
        progressTimer?.invalidate()

        metadataTimer = nil
        progressTimer = nil

        isRefreshing = false
        isMonitoring = false
    }

    // MARK: - Immediate UI Updates

    func togglePlayingState() {

        isPlaying.toggle()

        ignorePlaybackStateUntil =
            Date().addingTimeInterval(3.0)
    }

    func expectTrackChange() {

        ignorePlaybackStateUntil =
            Date().addingTimeInterval(0.8)

        // Ask for the new metadata shortly after
        // next/previous has been triggered.
        Task { @MainActor [weak self] in

            try? await Task.sleep(
                for: .milliseconds(450)
            )

            self?.refresh()
        }
    }

    // MARK: - Progress

    private func advanceProgress() {

        guard
            isPlaying,
            duration > 0,
            position < duration
        else {
            return
        }

        position = min(
            position + 0.25,
            duration
        )
    }

    // MARK: - Refresh

    func refresh() {

        guard !isRefreshing else {
            return
        }

        isRefreshing = true

        service.fetchCurrentMedia { [weak self] media in

            guard let self else {
                return
            }

            Task { @MainActor in

                self.apply(media)

                self.isRefreshing = false
            }
        }
    }

    private func apply(
        _ media: LiveMediaInfo
    ) {

        if media.title == "Nothing Playing",
           hasMedia {
            return
        }

        let metadataChanged =
            title != media.title ||
            artist != media.artist ||
            appName != media.appName

        title = media.title
        artist = media.artist
        appName = media.appName

        bundleIdentifier = media.bundleIdentifier
        source = media.source

        duration = media.duration
        
        if artworkURL != media.artworkURL {
            artworkURL = media.artworkURL

        }

        if Date() >= ignorePlaybackStateUntil {
            isPlaying = media.isPlaying
        }

        if metadataChanged ||
            !media.isPlaying ||
            abs(position - media.position) > 2 {

            position = media.position
        }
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
    func seek(to newPosition: Double) {

        guard duration > 0 else {
            return
        }

        let clampedPosition = min(
            max(newPosition, 0),
            duration
        )

        // Move UI immediately.
        position = clampedPosition

        // Tell the actual media application.
        service.seek(
            to: clampedPosition,
            source: source
        )
    }
}
