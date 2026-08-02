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

        print("READING SPOTIFY...")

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
                set playerStateText to player state as text
                set playerPositionText to player position as text
                set trackDurationText to duration of current track as text

                return trackNameText & "||" & artistNameText & "||" & albumNameText & "||" & playerStateText & "||" & playerPositionText & "||" & trackDurationText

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

        guard parts.count >= 6 else {
            print("INVALID SPOTIFY OUTPUT: \(output)")
            return nil
        }

        let stateText = cleaned(parts[3]).lowercased()

        return LiveMediaInfo(
            title: cleaned(parts[0]),
            artist: cleaned(parts[1]),
            appName: "Spotify",
            isPlaying:
                stateText == "playing" ||
                stateText.contains("playing"),
            position: parseNumber(parts[4]),
            duration: parseNumber(parts[5])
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
            isPlaying:
                stateText == "playing" ||
                stateText.contains("playing"),
            position: parseNumber(parts[3]),
            duration: parseNumber(parts[4])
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

        DispatchQueue.main.sync {
            
            print("Main thread:", Thread.isMainThread)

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
