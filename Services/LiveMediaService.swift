import AppKit
import Foundation

// MARK: - Media Information

struct LiveMediaInfo: Sendable {

    let title: String
    let artist: String
    let appName: String

    let isPlaying: Bool

    let position: Double
    let duration: Double

    static let empty = LiveMediaInfo(
        title: "Nothing Playing",
        artist: "Play something from your Mac",
        appName: "",
        isPlaying: false,
        position: 0,
        duration: 0
    )
}

// MARK: - Live Media Service

final class LiveMediaService: @unchecked Sendable {

    private let mediaQueue = DispatchQueue(
        label: "com.smartisland.live-media",
        qos: .utility
    )

    /*
     Safari polling is temporarily disabled because scanning
     every Safari tab can make the app slow.

     We will enable it again after Spotify and Apple Music
     are completely stable.
     */
    private let safariPollingEnabled = false

    // MARK: - Public Fetch

    func fetchCurrentMedia(
        completion: @escaping @Sendable (LiveMediaInfo) -> Void
    ) {
        mediaQueue.async { [weak self] in
            guard let self else {
                completion(.empty)
                return
            }

            let mediaInfo =
                self.fetchCurrentMediaSynchronously()

            completion(mediaInfo)
        }
    }

    // MARK: - Source Selection

    private func fetchCurrentMediaSynchronously()
        -> LiveMediaInfo {

        let spotify = readSpotify()
        let appleMusic = readAppleMusic()

        let safari: LiveMediaInfo?

        if safariPollingEnabled {
            safari = readSafariMedia()
        } else {
            safari = nil
        }

        // First prefer an actively playing source.

        if let spotify,
           spotify.isPlaying {
            return spotify
        }

        if let appleMusic,
           appleMusic.isPlaying {
            return appleMusic
        }

        if let safari,
           safari.isPlaying {
            return safari
        }

        // If nothing is playing, preserve paused metadata.

        if let spotify {
            return spotify
        }

        if let appleMusic {
            return appleMusic
        }

        if let safari {
            return safari
        }

        return .empty
    }

    // MARK: - Spotify

    private func readSpotify() -> LiveMediaInfo? {

        guard isApplicationRunning(
            bundleIdentifier: "com.spotify.client"
        ) else {
            return nil
        }

        let source = """
        tell application "Spotify"
            try
                set trackName to name of current track
                set artistName to artist of current track
                set playerStateText to player state as text
                set playerPositionValue to player position
                set trackDurationValue to duration of current track / 1000

                return trackName & "||" & artistName & "||" & playerStateText & "||" & playerPositionValue & "||" & trackDurationValue
            on error
                return "NO_MEDIA"
            end try
        end tell
        """

        guard let output = executeAppleScript(source),
              output != "NO_MEDIA"
        else {
            return nil
        }

        let parts = output.components(
            separatedBy: "||"
        )

        guard parts.count >= 5 else {
            return nil
        }

        let stateText = parts[2]
            .trimmingCharacters(
                in: .whitespacesAndNewlines
            )
            .lowercased()

        return LiveMediaInfo(
            title: cleaned(parts[0]),
            artist: cleaned(parts[1]),
            appName: "Spotify",
            isPlaying: stateText.contains("playing"),
            position: Double(cleaned(parts[3])) ?? 0,
            duration: Double(cleaned(parts[4])) ?? 0
        )
    }

    // MARK: - Apple Music

    private func readAppleMusic() -> LiveMediaInfo? {

        guard isApplicationRunning(
            bundleIdentifier: "com.apple.Music"
        ) else {
            return nil
        }

        let source = """
        tell application "Music"
            try
                if player state is stopped then
                    return "NO_MEDIA"
                end if

                set trackName to name of current track
                set artistName to artist of current track
                set playerStateText to player state as text
                set playerPositionValue to player position
                set trackDurationValue to duration of current track

                return trackName & "||" & artistName & "||" & playerStateText & "||" & playerPositionValue & "||" & trackDurationValue
            on error
                return "NO_MEDIA"
            end try
        end tell
        """

        guard let output = executeAppleScript(source),
              output != "NO_MEDIA"
        else {
            return nil
        }

        let parts = output.components(
            separatedBy: "||"
        )

        guard parts.count >= 5 else {
            return nil
        }

        let stateText = parts[2]
            .trimmingCharacters(
                in: .whitespacesAndNewlines
            )
            .lowercased()

        return LiveMediaInfo(
            title: cleaned(parts[0]),
            artist: cleaned(parts[1]),
            appName: "Apple Music",
            isPlaying: stateText.contains("playing"),
            position: Double(cleaned(parts[3])) ?? 0,
            duration: Double(cleaned(parts[4])) ?? 0
        )
    }

    // MARK: - Safari

    private func readSafariMedia() -> LiveMediaInfo? {

        guard isApplicationRunning(
            bundleIdentifier: "com.apple.Safari"
        ) else {
            return nil
        }

        let javascript = """
        (() => {
            const mediaElements = Array.from(
                document.querySelectorAll("video, audio")
            );

            const media =
                mediaElements.find(element => !element.paused)
                || mediaElements.first
                || mediaElements[0];

            if (!media) {
                return "NO_MEDIA";
            }

            const title =
                document.querySelector(
                    'meta[property="og:title"]'
                )?.content
                || document.title
                || "Safari Media";

            const artist =
                document.querySelector(
                    'meta[name="author"]'
                )?.content
                || location.hostname
                || "Safari";

            const state =
                media.paused
                ? "paused"
                : "playing";

            const position =
                Number.isFinite(media.currentTime)
                ? media.currentTime
                : 0;

            const duration =
                Number.isFinite(media.duration)
                ? media.duration
                : 0;

            return [
                title,
                artist,
                state,
                position,
                duration
            ].join("||");
        })();
        """

        let escapedJavaScript = javascript
            .replacingOccurrences(
                of: "\\",
                with: "\\\\"
            )
            .replacingOccurrences(
                of: "\"",
                with: "\\\""
            )
            .replacingOccurrences(
                of: "\n",
                with: " "
            )

        let source = """
        tell application "Safari"
            try
                if (count of windows) is 0 then
                    return "NO_MEDIA"
                end if

                repeat with browserWindow in windows
                    repeat with browserTab in tabs of browserWindow
                        try
                            set mediaResult to do JavaScript "\(escapedJavaScript)" in browserTab

                            if mediaResult is not "NO_MEDIA" then
                                return mediaResult
                            end if
                        end try
                    end repeat
                end repeat

                return "NO_MEDIA"
            on error
                return "NO_MEDIA"
            end try
        end tell
        """

        guard let output = executeAppleScript(source),
              output != "NO_MEDIA"
        else {
            return nil
        }

        let parts = output.components(
            separatedBy: "||"
        )

        guard parts.count >= 5 else {
            return nil
        }

        return LiveMediaInfo(
            title: cleaned(parts[0]),
            artist: cleaned(parts[1]),
            appName: "Safari",
            isPlaying:
                cleaned(parts[2]).lowercased()
                == "playing",
            position: Double(cleaned(parts[3])) ?? 0,
            duration: Double(cleaned(parts[4])) ?? 0
        )
    }

    // MARK: - Application State

    private func isApplicationRunning(
        bundleIdentifier: String
    ) -> Bool {
        NSWorkspace.shared.runningApplications.contains {
            $0.bundleIdentifier == bundleIdentifier
        }
    }

    // MARK: - AppleScript Execution

    private func executeAppleScript(
        _ source: String
    ) -> String? {

        guard let script = NSAppleScript(
            source: source
        ) else {
            print(
                "LIVE MEDIA ERROR: Could not create AppleScript"
            )

            return nil
        }

        var error: NSDictionary?

        let result = script.executeAndReturnError(
            &error
        )

        if let error {

            let errorNumber =
                error[NSAppleScript.errorNumber]
                as? Int ?? 0

            // App unavailable or not running.
            // This is expected and should remain silent.
            if errorNumber == -600 {
                return nil
            }

            let appName =
                error[NSAppleScript.errorAppName]
                as? String ?? "Unknown"

            let message =
                error[NSAppleScript.errorMessage]
                as? String ?? "Unknown error"

            print("""
            ------------------------------
            LIVE MEDIA ERROR
            App     : \(appName)
            Code    : \(errorNumber)
            Message : \(message)
            ------------------------------
            """)

            return nil
        }

        return result.stringValue
    }

    // MARK: - Helpers

    private func cleaned(
        _ value: String
    ) -> String {
        value.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
    }
}
