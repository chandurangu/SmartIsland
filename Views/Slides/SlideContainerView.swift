import SwiftUI

struct SlideContainerView: View {

    @ObservedObject var navigation: NavigationState

    var body: some View {
        Group {
            switch navigation.selectedHomeTool {

            case .media:
                placeholder(
                    icon: "music.note",
                    title: "Media"
                )

            case .webcam:
                placeholder(
                    icon: "video.fill",
                    title: "Webcam"
                )

            case .calculator:
                placeholder(
                    icon: "plus.forwardslash.minus",
                    title: "Calculator"
                )
            case .pomodoro:
                placeholder(
                    icon: "timer",
                    title: "Pomodoro"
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
                placeholder(
                    icon: "person.2.fill",
                    title: "Meeting Mode"
                )

            case .coder:
                placeholder(
                    icon: "chevron.left.forwardslash.chevron.right",
                    title: "Coder Mode"
                )
            }
        }
    }

    private func placeholder(
        icon: String,
        title: String
    ) -> some View {
        VStack(spacing: 12) {

            Image(systemName: icon)
                .font(.system(size: 30, weight: .medium))
                .foregroundStyle(.white.opacity(0.55))

            Text(title)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(.white.opacity(0.9))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
