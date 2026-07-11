import SwiftUI

struct ShortcutBar: View {

    @ObservedObject var navigation: NavigationState

    var body: some View {
        HStack(spacing: 0) {

            shortcut(.webcam)

            divider

            shortcut(.calculator)

            divider

            shortcut(.pomodoro)

            divider

            shortcut(.games)

            divider

            shortcut(.meeting)

            divider

            shortcut(.coder)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white.opacity(0.035))
        .clipShape(cardShape)
        .overlay {
            cardShape
                .stroke(
                    Color.white.opacity(0.07),
                    lineWidth: 0.7
                )
        }
    }

    // MARK: - Shortcut

    private func shortcut(
        _ tool: HomeTool
    ) -> some View {
        Button {
            navigation.openHomeTool(tool)
        } label: {
            VStack(spacing: 6) {

                Image(systemName: tool.icon)
                    .font(.system(size: 14, weight: .medium))

                Text(shortTitle(for: tool))
                    .font(.system(size: 8, weight: .medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .foregroundStyle(
                navigation.selectedHomeTool == tool
                ? SmartIslandTheme.color(for: tool)
                : Color.white.opacity(0.46)
            
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
            .background {
                if navigation.selectedHomeTool == tool {
                    SmartIslandTheme
                        .color(for: tool)
                        .opacity(0.12)
                }
            }
        }
        .buttonStyle(.plain)
    }

    private func shortTitle(
        for tool: HomeTool
    ) -> String {
        switch tool {

        case .media:
            return "Media"

        case .webcam:
            return "Webcam"

        case .calculator:
            return "Calc"

        case .pomodoro:
            return "Focus"

        case .games:
            return "Games"

        case .meeting:
            return "Meet"

        case .coder:
            return "Coder"
        }
    }

    // MARK: - Styling

    private var divider: some View {
        Rectangle()
            .fill(Color.white.opacity(0.07))
            .frame(width: 0.7)
    }

    private var cardShape: RoundedRectangle {
        RoundedRectangle(
            cornerRadius: 22,
            style: .continuous
        )
    }
}
