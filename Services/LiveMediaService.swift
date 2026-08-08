import AppKit
import Foundation

// MARK: - Media Information

// MARK: - Media Source

enum MediaSource: String, Sendable {

    case spotify
    case appleMusic
    case safari
    case none
}

// MARK: - Media Information

struct LiveMediaInfo: Sendable {

    let title: String

    let artist: String

    let appName: String

    let bundleIdentifier: String

    let source: MediaSource

    let isPlaying: Bool

    let position: Double

    let duration: Double
    
    let artworkURL: String

    static let empty = LiveMediaInfo(

        title: "Nothing Playing",

        artist: "Play something from your Mac",

        appName: "",

        bundleIdentifier: "",

        source: .none,

        isPlaying: false,

        position: 0,

        duration: 0,
        
        artworkURL: ""
    )
}

// MARK: - Live Media Service

final class LiveMediaService: @unchecked Sendable {
    
    private let mediaQueue = DispatchQueue(
        label: "com.smartisland.live-media",
        qos: .userInitiated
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
                DispatchQueue.main.async {
                    completion(.empty)
                }
                return
            }

            let mediaInfo =
                self.fetchCurrentMediaSynchronously()

            DispatchQueue.main.async {
                completion(mediaInfo)
            }
        }
    }
    
    // MARK: - Seek

    func seek(
        to position: Double,
        source: MediaSource
    ) {

        guard position.isFinite,
              position >= 0
        else {
            return
        }

        mediaQueue.async { [weak self] in

            guard let self else {
                return
            }

            switch source {

            case .spotify:

                let safePosition = max(position, 0)

                let script = """
                tell application "Spotify"
                    try
                        set player position to \(safePosition)
                    end try
                end tell
                """

                _ = self.executeAppleScript(script)

            case .appleMusic:

                let safePosition = max(position, 0)

                let script = """
                tell application "Music"
                    try
                        set player position to \(safePosition)
                    end try
                end tell
                """

                _ = self.executeAppleScript(script)

            case .safari, .none:
                break
            }
        }
    }
    
// MARK: - Source Selection

    private func fetchCurrentMediaSynchronously() -> LiveMediaInfo {

        // 1. Spotify
        if let spotify = readSpotify() {
            return spotify
        }

        // 2. Apple Music
        if let appleMusic = readAppleMusic() {
            return appleMusic
        }

        // 3. Safari
        if safariPollingEnabled,
           let safari = readSafariMedia() {
            return safari
        }

        // 4. Nothing currently available
        return .empty
    }
    // MARK: - Spotify

    private func readSpotify() -> LiveMediaInfo? {

        guard isApplicationRunning(
            bundleIdentifier: "com.spotify.client"
        ) else {
            print("Spotify not running")
            return nil
        }

        
        
        let source = """
        tell application "Spotify"
            try
                if player state is stopped then
                    return "NO_MEDIA"
                end if

                set trackNameText to name of current track as text
                set artistNameText to artist of current track as text
                set albumNameText to album of current track as text
                set artworkURLText to artwork url of current track as text
                set playerStateText to player state as text
                set playerPositionText to player position as text
                set trackDurationText to duration of current track as text

                return trackNameText & "||" & artistNameText & "||" & albumNameText & "||" & playerStateText & "||" & playerPositionText & "||" & trackDurationText & "||" & artworkURLText

            on error errorMessage number errorNumber
                return "SCRIPT_ERROR||" & errorNumber & "||" & errorMessage
            end try
        end tell
        """

        guard let output = executeAppleScript(source),
              output != "NO_MEDIA"
        else {
            return nil
        }
        
        if output.hasPrefix("SCRIPT_ERROR") {
            print("SPOTIFY ERROR: \(output)")
            return nil
        }

        let parts = output.components(separatedBy: "||")

        guard parts.count >= 7 else {
            print("INVALID SPOTIFY OUTPUT: \(output)")
            return nil
        }

        let stateText = cleaned(parts[3]).lowercased()

        return LiveMediaInfo(
            title: cleaned(parts[0]),
            artist: cleaned(parts[1]),
            appName: "Spotify",
            bundleIdentifier: "com.spotify.client",
            source: .spotify,
            isPlaying:
                stateText == "playing" ||
                stateText.contains("playing"),
            position: parseNumber(parts[4]),
            duration: parseNumber(parts[5]) / 1000.0,
            artworkURL: cleaned(parts[6])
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

                set trackNameText to name of current track as text
                set artistNameText to artist of current track as text
                set playerStateText to player state as text
                set playerPositionText to player position as text
                set trackDurationText to duration of current track as text

                return trackNameText & "||" & artistNameText & "||" & playerStateText & "||" & playerPositionText & "||" & trackDurationText
            on error errorMessage number errorNumber
                return "SCRIPT_ERROR||" & errorNumber & "||" & errorMessage
            end try
        end tell
        """

        guard let output = executeAppleScript(source),
              output != "NO_MEDIA"
        else {
            return nil
        }

        if output.hasPrefix("SCRIPT_ERROR") {
            print("APPLE MUSIC METADATA ERROR: \(output)")
            return nil
        }

        let parts = output.components(
            separatedBy: "||"
        )

        guard parts.count >= 5 else {
            print("APPLE MUSIC INVALID OUTPUT: \(output)")
            return nil
        }

        let stateText = cleaned(parts[2])
            .lowercased()

        return LiveMediaInfo(
            title: cleaned(parts[0]),
            artist: cleaned(parts[1]),
            appName: "Apple Music",
            bundleIdentifier: "com.apple.Music",
            source: .appleMusic,
            isPlaying:
                stateText == "playing" ||
                stateText.contains("playing"),
            position: parseNumber(parts[3]),
            duration: parseNumber(parts[4]),
            artworkURL: ""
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
            bundleIdentifier: "com.apple.Safari",
            source: .safari,
            isPlaying:
                cleaned(parts[2]).lowercased() == "playing",
            position: Double(cleaned(parts[3])) ?? 0,
            duration: Double(cleaned(parts[4])) ?? 0,
            artworkURL: ""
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

        DispatchQueue.main.sync {

            guard let script = NSAppleScript(source: source) else {
                print("Cannot create script")
                return nil
            }

            var error: NSDictionary?

            let result = script.executeAndReturnError(&error)

            if let error {
                print(error)
                return nil
            }

            return result.stringValue
        }
    }
    // MARK: - Helpers

    private func cleaned(
        _ value: String
    ) -> String {
        value.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
    }
    private func parseNumber(
        _ value: String
    ) -> Double {

        let cleanedValue = cleaned(value)
            .replacingOccurrences(
                of: ",",
                with: "."
            )

        return Double(cleanedValue) ?? 0
    }
}
