import SwiftUI

struct UtilityPanel: View {

    @ObservedObject var navigation: NavigationState

    var body: some View {
        VStack(spacing: 14) {

            notificationSection

            shortcutSection

            weatherSection
        }
    }

    // MARK: - Notification Section

    private var notificationSection: some View {
        VStack(alignment: .leading, spacing: 8) {

            Text("Notifications")
                .font(.headline)
                .foregroundStyle(.white)

            Text("No new notifications")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(
                cornerRadius: 24,
                style: .continuous
            )
            .fill(.white.opacity(0.05))
        }
    }

    // MARK: - Shortcut Section

    private var shortcutSection: some View {
        VStack(spacing: 0) {

            HStack(spacing: 0) {
                shortcut(
                    icon: "video.fill",
                    title: "Webcam",
                    tool: .webcam
                )

                verticalDivider

                shortcut(
                    icon: "plus.forwardslash.minus",
                    title: "Calc",
                    tool: .calculator
                )
            }

            horizontalDivider

            HStack(spacing: 0) {
                shortcut(
                    icon: "timer",
                    title: "Focus",
                    tool: .pomodoro
                )

                verticalDivider

                shortcut(
                    icon: "gamecontroller.fill",
                    title: "Games",
                    tool: .games
                )
            }

            horizontalDivider

            HStack(spacing: 0) {
                shortcut(
                    icon: "person.2.fill",
                    title: "Meeting",
                    tool: .meeting
                )

                verticalDivider

                shortcut(
                    icon: "chevron.left.forwardslash.chevron.right",
                    title: "Coder",
                    tool: .coder
                )
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 210)
        .background {
            RoundedRectangle(
                cornerRadius: 24,
                style: .continuous
            )
            .fill(.white.opacity(0.05))
        }
        .clipShape(
            RoundedRectangle(
                cornerRadius: 24,
                style: .continuous
            )
        )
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
    }

    private func shortcut(
        icon: String,
        title: String,
        tool: HomeTool
    ) -> some View {
        Button {
            navigation.openHomeTool(tool)
        } label: {
            VStack(spacing: 7) {

                Image(systemName: icon)
                    .font(.system(size: 17, weight: .medium))

                Text(title)
                    .font(.system(size: 9, weight: .medium))
                    .lineLimit(1)
            }
            .foregroundStyle(
                navigation.selectedHomeTool == tool
                ? Color.white
                : Color.white.opacity(0.5)
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
            .background {
                if navigation.selectedHomeTool == tool {
                    Color.white.opacity(0.07)
                }
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Dividers

    private var verticalDivider: some View {
        Rectangle()
            .fill(Color.white.opacity(0.07))
            .frame(width: 0.7)
    }

    private var horizontalDivider: some View {
        Rectangle()
            .fill(Color.white.opacity(0.07))
            .frame(height: 0.7)
    }

    // MARK: - Weather Section

    private var weatherSection: some View {
        HStack {

            Label(
                "28° Hyderabad",
                systemImage: "cloud.sun.fill"
            )

            Spacer()

            Text("2 min")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .font(.subheadline)
        .foregroundStyle(.white)
        .padding(16)
        .background {
            RoundedRectangle(
                cornerRadius: 24,
                style: .continuous
            )
            .fill(.white.opacity(0.05))
        }
    }
}
