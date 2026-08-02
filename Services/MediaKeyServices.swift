import AppKit
import CoreGraphics
import Foundation

final class MediaKeyService {

    static let shared = MediaKeyService()

    private let controlQueue = DispatchQueue(
        label: "com.smartisland.media-control",
        qos: .userInitiated
    )

    private init() {}

    // MARK: - Public Controls

    func previousTrack() {
        performControl(
            spotifyCommand: "previous track",
            musicCommand: "previous track",
            fallbackKey: .previous
        )
    }

    func playPause() {
        performControl(
            spotifyCommand: "playpause",
            musicCommand: "playpause",
            fallbackKey: .playPause
        )
    }

    func nextTrack() {
        performControl(
            spotifyCommand: "next track",
            musicCommand: "next track",
            fallbackKey: .next
        )
    }

    // MARK: - Control Selection

    private func performControl(
        spotifyCommand: String,
        musicCommand: String,
        fallbackKey: MediaKey
    ) {
        controlQueue.async { [weak self] in
            guard let self else {
                return
            }

            /*
             Prefer the app currently producing media.

             Spotify is checked first because Spotify may remain
             open while Music is not being used.
             */

            if self.isRunning(
                bundleIdentifier: "com.spotify.client"
            ) {
                let success = self.runAppleScript(
                    """
                    tell application "Spotify"
                        \(spotifyCommand)
                    end tell
                    """
                )

                if success {
                    print(
                        "MEDIA CONTROL: Spotify \(spotifyCommand)"
                    )

                    return
                }
            }

            if self.isRunning(
                bundleIdentifier: "com.apple.Music"
            ) {
                let success = self.runAppleScript(
                    """
                    tell application "Music"
                        \(musicCommand)
                    end tell
                    """
                )

                if success {
                    print(
                        "MEDIA CONTROL: Music \(musicCommand)"
                    )

                    return
                }
            }

            // Browser or another media application.
            self.sendSystemMediaKey(
                fallbackKey
            )
        }
    }

    // MARK: - Running Applications

    private func isRunning(
        bundleIdentifier: String
    ) -> Bool {
        NSWorkspace.shared
            .runningApplications
            .contains {
                $0.bundleIdentifier
                    == bundleIdentifier
            }
    }

    // MARK: - AppleScript

    @discardableResult
    private func runAppleScript(
        _ source: String
    ) -> Bool {
        guard let script = NSAppleScript(
            source: source
        ) else {
            print(
                "MEDIA CONTROL ERROR: Script creation failed"
            )

            return false
        }

        var error: NSDictionary?

        script.executeAndReturnError(
            &error
        )

        if let error {
            let errorCode =
                error[NSAppleScript.errorNumber]
                as? Int ?? 0

            let errorMessage =
                error[NSAppleScript.errorMessage]
                as? String ?? "Unknown error"

            print(
                """
                ------------------------------
                MEDIA CONTROL ERROR
                Code    : \(errorCode)
                Message : \(errorMessage)
                ------------------------------
                """
            )

            return false
        }

        return true
    }

    // MARK: - System Media Keys

    private enum MediaKey: Int32 {
        case playPause = 16
        case next = 19
        case previous = 20
    }

    private func sendSystemMediaKey(
        _ key: MediaKey
    ) {
        postSystemMediaKey(
            key,
            isKeyDown: true
        )

        Thread.sleep(
            forTimeInterval: 0.05
        )

        postSystemMediaKey(
            key,
            isKeyDown: false
        )

        print(
            "MEDIA CONTROL: System key \(key)"
        )
    }

    private func postSystemMediaKey(
        _ key: MediaKey,
        isKeyDown: Bool
    ) {
        let keyState: Int32 =
            isKeyDown ? 0xA : 0xB

        let data1 =
            Int(key.rawValue << 16)
            | Int(keyState << 8)

        guard let event = NSEvent.otherEvent(
            with: .systemDefined,
            location: .zero,
            modifierFlags: [],
            timestamp:
                ProcessInfo.processInfo.systemUptime,
            windowNumber: 0,
            context: nil,
            subtype: 8,
            data1: data1,
            data2: -1
        ) else {
            print(
                "MEDIA CONTROL ERROR: Event creation failed"
            )

            return
        }

        guard let cgEvent = event.cgEvent else {
            print(
                "MEDIA CONTROL ERROR: CGEvent unavailable"
            )

            return
        }

        cgEvent.post(
            tap: .cghidEventTap
        )
    }
}
