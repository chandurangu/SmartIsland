import AppKit

final class MediaKeyService {

    static let shared = MediaKeyService()

    private init() {}

    // MARK: - Public Controls

    func previousTrack() {
        sendMediaKey(.previous)
    }

    func playPause() {
        sendMediaKey(.playPause)
    }

    func nextTrack() {
        sendMediaKey(.next)
    }

    // MARK: - Media Keys

    private enum MediaKey: Int32 {

        // macOS system-defined media-key values
        case playPause = 16
        case next = 19
        case previous = 20
    }

    private func sendMediaKey(_ key: MediaKey) {

        postMediaKey(
            key,
            keyDown: true
        )

        DispatchQueue.main.asyncAfter(
            deadline: .now() + 0.05
        ) {
            self.postMediaKey(
                key,
                keyDown: false
            )
        }
    }

    private func postMediaKey(
        _ key: MediaKey,
        keyDown: Bool
    ) {

        let keyState: Int32 =
            keyDown ? 0xA : 0xB

        let data1 =
            Int(key.rawValue << 16)
            | Int(keyState << 8)

        guard let event = NSEvent.otherEvent(
            with: .systemDefined,
            location: .zero,
            modifierFlags: [],
            timestamp: ProcessInfo.processInfo.systemUptime,
            windowNumber: 0,
            context: nil,
            subtype: 8,
            data1: data1,
            data2: -1
        ) else {
            print("MEDIA KEY ERROR: Could not create event")
            return
        }

        event.cgEvent?.post(
            tap: .cghidEventTap
        )
    }
}
