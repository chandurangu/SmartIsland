import SwiftUI
import AppKit

struct MediaCard: View {
    
    @ObservedObject var navigation: NavigationState
    @ObservedObject private var media = LiveMediaState.shared
    @State private var isProgressHovering = false
    @State private var isSeeking = false
    @State private var seekProgress: Double = 0
    
    var body: some View {
        ZStack {
            
            selectedToolContent
                .id(navigation.selectedHomeTool)
                .transition(mediaTransition)
                .frame(
                    maxWidth: .infinity,
                    maxHeight: .infinity
                )
                .padding(
                    .bottom,
                    navigation.openHomeTools.count > 1
                    ? 24
                    : 0
                )
            
            if navigation.openHomeTools.count > 1 {
                VStack {
                    Spacer()
                    
                    mediaSlideDots
                        .padding(.bottom, 8)
                }
                .transition(
                    .opacity.combined(
                        with: .move(edge: .bottom)
                    )
                )
            }
        }
        .animation(
            .spring(
                response: 0.42,
                dampingFraction: 0.88
            ),
            value: navigation.selectedHomeTool
        )
        .animation(
            .easeInOut(duration: 0.16),
            value: media.isPlaying
        )
        .animation(
            .easeOut(duration: 0.2),
            value: navigation.openHomeTools.count
        )
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
        .background {
            RoundedRectangle(
                cornerRadius: 24,
                style: .continuous
            )
            .fill(Color.white.opacity(0.035))
        }
        .overlay {
            RoundedRectangle(
                cornerRadius: 24,
                style: .continuous
            )
            .stroke(
                Color.white.opacity(0.07),
                lineWidth: 0.7
            )
        }
        .clipShape(
            RoundedRectangle(
                cornerRadius: 24,
                style: .continuous
            )
        )
        .onAppear {
            media.startMonitoring()
        }
    }
    
    // MARK: - Media Header
    
    private var header: some View {
        HStack {
            
            VStack(
                alignment: .leading,
                spacing: 3
            ) {
                Text("NOW PLAYING")
                    .font(
                        .system(
                            size: 10,
                            weight: .semibold
                        )
                    )
                    .tracking(1.1)
                    .foregroundStyle(
                        .white.opacity(0.35)
                    )
                
                Text("Media")
                    .font(
                        .system(
                            size: 16,
                            weight: .semibold
                        )
                    )
                    .foregroundStyle(
                        .white.opacity(0.9)
                    )
            }
            
            Spacer()
            
            Image(
                systemName: media.isPlaying
                ? "speaker.wave.2.fill"
                : "speaker.fill"
            )
            .font(
                .system(
                    size: 13,
                    weight: .medium
                )
            )
            .foregroundStyle(
                .white.opacity(0.4)
            )
            .contentTransition(
                .symbolEffect(.replace)
            )
        }
    }
    
    // MARK: - Main Media Information
    
    private var mainContent: some View {
        HStack(spacing: 16) {
            
            artworkPlaceholder
            
            VStack(
                alignment: .leading,
                spacing: 7
            ) {
                
                Text(media.title)
                    .font(
                        .system(
                            size: 18,
                            weight: .semibold
                        )
                    )
                    .foregroundStyle(
                        .white.opacity(0.9)
                    )
                    .lineLimit(1)
                
                HStack(spacing: 5) {
                    
                    appIcon
                    
                    Text(mediaSubtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .lineLimit(1)
                
                .contentTransition(.opacity)
                .animation(
                    .easeInOut(duration: 0.20),
                    value: media.title
                )
                .contentTransition(.opacity)
                .animation(
                    .easeInOut(duration: 0.20),
                    value: mediaSubtitle
                )
                
                progressSection
                    .padding(.top, 8)
            }
            
            Spacer(minLength: 0)
        }
    }
    
    private var artworkPlaceholder: some View {
        ZStack {

            RoundedRectangle(
                cornerRadius: 17,
                style: .continuous
            )
            .fill(Color.white.opacity(0.07))

            if let url = URL(string: media.artworkURL),
               !media.artworkURL.isEmpty {

                AsyncImage(url: url) { phase in

                    switch phase {

                    case .success(let image):

                        image
                            .resizable()
                            .scaledToFill()
                            .transition(.opacity)

                    case .failure:

                        artworkFallback

                    case .empty:

                        ProgressView()
                            .controlSize(.small)
                            .tint(
                                .white.opacity(0.4)
                            )

                    @unknown default:

                        artworkFallback
                    }
                }

            } else {

                artworkFallback
            }
        }
        .id(media.artworkURL)
        .animation(
            .easeInOut(duration: 0.22),
            value: media.artworkURL
        )
        .frame(
            width: 94,
            height: 94
        )
        .clipShape(
            RoundedRectangle(
                cornerRadius: 17,
                style: .continuous
            )
        )
    }
    
    private var artworkFallback: some View {
        Image(
            systemName: media.hasMedia
                ? "music.note"
                : "music.note.list"
        )
        .font(
            .system(
                size: 28,
                weight: .medium
            )
        )
        .foregroundStyle(
            .white.opacity(0.3)
        )
    }
    
    
    private var mediaSubtitle: String {
        guard !media.appName.isEmpty else {
            return media.artist
        }
        
        guard !media.artist.isEmpty else {
            return media.appName
        }
        
        return "\(media.artist) • \(media.appName)"
    }
    
    // MARK: - Progress
    
    private var progressSection: some View {

        VStack(spacing: 5) {

            GeometryReader { geometry in

                let width = geometry.size.width

                let displayedProgress =
                    isSeeking
                    ? seekProgress
                    : media.progress

                let progressWidth =
                    width * displayedProgress

                ZStack(alignment: .leading) {

                    // Background track
                    Capsule()
                        .fill(
                            Color.white.opacity(0.10)
                        )
                        .frame(height: 4)

                    // Filled progress
                    Capsule()
                        .fill(
                            Color.white.opacity(0.82)
                        )
                        .frame(
                            width: max(
                                progressWidth,
                                0
                            ),
                            height: 4
                        )

                    // Playhead
                    if media.hasMedia &&
                        media.duration > 0 {

                        Circle()
                            .fill(Color.white)
                            .frame(
                                width: 8,
                                height: 8
                            )
                            .scaleEffect(
                                isSeeking
                                    ? 1.35
                                    : isProgressHovering
                                        ? 1.18
                                        : 1
                            )
                            .shadow(
                                color:
                                    .white.opacity(
                                        isSeeking
                                            ? 0.35
                                            : 0
                                    ),
                                radius: 4
                            )
                            .offset(
                                x: max(
                                    0,
                                    min(
                                        progressWidth - 4,
                                        width - 8
                                    )
                                )
                            )
                    }
                }
                .frame(
                    width: width,
                    height: 18
                )
                .contentShape(Rectangle())

                // IMPORTANT:
                // Gesture is attached to the whole hit area,
                // not the tiny 4px progress track.
                .gesture(
                    DragGesture(
                        minimumDistance: 0
                    )
                    .onChanged { value in

                        guard
                            media.duration > 0,
                            width > 0
                        else {
                            return
                        }

                        isSeeking = true

                        seekProgress = min(
                            max(
                                value.location.x / width,
                                0
                            ),
                            1
                        )
                    }
                    .onEnded { value in

                        guard
                            media.duration > 0,
                            width > 0
                        else {
                            isSeeking = false
                            return
                        }

                        let finalProgress =
                            min(
                                max(
                                    value.location.x / width,
                                    0
                                ),
                                1
                            )

                        let newPosition =
                            media.duration
                            * finalProgress

                        // Keep the UI at the selected point.
                        seekProgress = finalProgress

                        // Actually move Spotify/Music.
                        media.seek(
                            to: newPosition
                        )

                        isSeeking = false
                    }
                )
                .onHover { hovering in

                    withAnimation(
                        .easeOut(
                            duration: 0.12
                        )
                    ) {
                        isProgressHovering =
                            hovering
                    }
                }
            }
            .frame(height: 18)

            HStack {

                Text(
                    formatTime(
                        isSeeking
                            ? media.duration
                                * seekProgress
                            : media.position
                    )
                )

                Spacer()

                Text(
                    formatTime(
                        media.duration
                    )
                )
            }
            .font(
                .system(
                    size: 9,
                    weight: .medium,
                    design: .rounded
                )
            )
            .monospacedDigit()
            .foregroundStyle(
                .white.opacity(0.34)
            )
        }
    }
    
    
    // MARK: - Media Controls
    
    private var controls: some View {
        HStack(spacing: 24) {
            
            mediaButton(
                icon: "backward.fill"
            ) {
                media.expectTrackChange()
                MediaKeyService.shared.previousTrack()
            }
            
            mediaButton(
                icon: media.isPlaying
                ? "pause.fill"
                : "play.fill"
            ) {
                media.togglePlayingState()
                MediaKeyService.shared.playPause()
            }
            .frame(
                width: 38,
                height: 38
            )
            .background {
                Circle()
                    .fill(
                        Color.white.opacity(0.1)
                    )
            }
            
            mediaButton(
                icon: "forward.fill"
            ) {
                media.expectTrackChange()
                MediaKeyService.shared.nextTrack()
            }
        }
    }
    
    private func mediaButton(
        icon: String,
        action: @escaping () -> Void
    ) -> some View {

        MediaControlButton(
            icon: icon,
            action: action
        )
    }
    private struct MediaControlButton: View {

        let icon: String
        let action: () -> Void

        @State private var isHovering = false
        @State private var isPressed = false
        @State private var kick: CGFloat = 0

        private var direction: CGFloat {

            if icon.contains("forward") {
                return 1
            }

            if icon.contains("backward") {
                return -1
            }

            return 0
        }

        var body: some View {

            Button {

                animatePress()
                action()

            } label: {

                Image(systemName: icon)
                    .font(
                        .system(
                            size: 14,
                            weight: .semibold
                        )
                    )
                    .foregroundStyle(
                        .white.opacity(
                            isHovering ? 1 : 0.82
                        )
                    )
                    .frame(
                        width: 32,
                        height: 32
                    )
                    .background {
                        Circle()
                            .fill(
                                Color.white.opacity(
                                    isHovering
                                        ? 0.09
                                        : 0
                                )
                            )
                    }
                    .scaleEffect(
                        isPressed
                            ? 0.82
                            : isHovering
                                ? 1.08
                                : 1
                    )
                    .offset(x: kick)
                    .contentShape(Circle())
                    .contentTransition(
                        .symbolEffect(.replace)
                    )
            }
            .buttonStyle(.plain)
            .onHover { hovering in

                withAnimation(
                    .easeOut(duration: 0.12)
                ) {
                    isHovering = hovering
                }
            }
        }

        private func animatePress() {

            // Immediate tactile press
            withAnimation(
                .easeOut(duration: 0.07)
            ) {
                isPressed = true
                kick = direction * 5
            }

            // Spring back
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.08
            ) {

                withAnimation(
                    .spring(
                        response: 0.28,
                        dampingFraction: 0.55
                    )
                ) {
                    isPressed = false
                    kick = 0
                }
            }
        }
    }
    
    
    // MARK: - Selected Tool Content
    
    @ViewBuilder
    private var selectedToolContent: some View {
        switch navigation.selectedHomeTool {
            
        case .media:
            mediaContent
            
        case .webcam:
            WebcamView()
            
        case .calculator:
            CalculatorView()
            
        case .pomodoro:
            toolPage(
                title: "Focus",
                subtitle:
                    "Pomodoro controls will appear here",
                icon: "timer"
            )
            
        case .games:
            GamesView { game in
                
                switch game {
                    
                case .game2048:
                    print("2048")
                    
                case .flappyBird:
                    print("Flappy Bird")
                    
                case .snake:
                    print("Snake")
                    
                case .tetris:
                    print("Tetris")
                }
            }
        case .meeting:
            toolPage(
                title: "Meeting Mode",
                subtitle:
                    "Meeting controls will appear here",
                icon: "person.2.fill"
            )
            
        case .coder:
            toolPage(
                title: "Coder Mode",
                subtitle:
                    "Developer tools will appear here",
                icon:
                    "chevron.left.forwardslash.chevron.right"
            )
        }
    }
    
    // MARK: - Transition
    
    private var mediaTransition: AnyTransition {
        let insertionEdge: Edge =
        navigation.homeToolDirection > 0
        ? .trailing
        : .leading
        
        let removalEdge: Edge =
        navigation.homeToolDirection > 0
        ? .leading
        : .trailing
        
        return .asymmetric(
            insertion:
                    .move(edge: insertionEdge)
                    .combined(with: .opacity),
            
            removal:
                    .move(edge: removalEdge)
                    .combined(with: .opacity)
        )
    }
    
    // MARK: - Placeholder Tool Page
    
    private func toolPage(
        title: String,
        subtitle: String,
        icon: String
    ) -> some View {
        VStack(spacing: 12) {
            
            Image(systemName: icon)
                .font(
                    .system(
                        size: 28,
                        weight: .medium
                    )
                )
                .foregroundStyle(
                    .white.opacity(0.55)
                )
            
            Text(title)
                .font(
                    .system(
                        size: 18,
                        weight: .semibold
                    )
                )
                .foregroundStyle(
                    .white.opacity(0.9)
                )
            
            Text(subtitle)
                .font(.system(size: 11))
                .foregroundStyle(
                    .white.opacity(0.4)
                )
        }
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
        .padding(.bottom, 8)
    }
    
    // MARK: - Media Page
    
    private var mediaContent: some View {
        VStack(spacing: 0) {
            
            header
            
            Spacer(minLength: 8)
            
            mainContent
            
            Spacer(minLength: 6)
            
            controls
            
            if navigation.openHomeTools.count > 1 {
                Color.clear
                    .frame(height: 16)
            }
        }
        .padding(18)
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
    }
    
    // MARK: - Page Dots
    
    private var mediaSlideDots: some View {
        MacPageDots(
            items:
                navigation.openHomeTools,
            selectedItem:
                navigation.selectedHomeTool,
            selectItem: { tool in
                navigation.selectHomeTool(tool)
            },
            closeItem: { tool in
                navigation.closeHomeTool(tool)
            },
            canClose: { tool in
                tool != .media
            }
        )
    }
    
    // MARK: - Helpers
    
    private func formatTime(
        _ seconds: Double
    ) -> String {
        guard
            seconds.isFinite,
            seconds >= 0
        else {
            return "0:00"
        }
        
        let totalSeconds = Int(seconds)
        let minutes = totalSeconds / 60
        let remainingSeconds =
        totalSeconds % 60
        
        return String(
            format: "%d:%02d",
            minutes,
            remainingSeconds
        )
    }
    
    private func refreshMedia(
        after delay: TimeInterval
    ) {
        DispatchQueue.main.asyncAfter(
            deadline: .now() + delay
        ) {
            media.refresh()
        }
    }
    @ViewBuilder
    private var appIcon: some View {
        
        if let icon = installedMediaAppIcon {
            
            Image(nsImage: icon)
                .resizable()
                .scaledToFit()
                .frame(
                    width: 15,
                    height: 15
                )
            
        } else {
            
            Image(systemName: "music.note")
                .font(
                    .system(
                        size: 11,
                        weight: .medium
                    )
                )
                .foregroundStyle(
                    .white.opacity(0.7)
                )
                .frame(
                    width: 15,
                    height: 15
                )
        }
    }
    
    private var installedMediaAppIcon: NSImage? {
        
        guard !media.bundleIdentifier.isEmpty else {
            return nil
        }
        
        guard let appURL =
                NSWorkspace.shared.urlForApplication(
                    withBundleIdentifier:
                        media.bundleIdentifier
                )
        else {
            return nil
        }
        
        return NSWorkspace.shared.icon(
            forFile: appURL.path
        )
    }
}
