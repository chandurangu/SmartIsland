import SwiftUI

struct WorkspacePageView: View {

    let page: WorkspacePage

    var body: some View {
        VStack(spacing: 0) {

            pageHeader

            content
        }
        .padding(
            .horizontal,
            IslandLayout.homeHorizontalPadding
        )
        .padding(
            .top,
            IslandLayout.homeTopPadding
        )
        .padding(
            .bottom,
            IslandLayout.workspaceReservedHeight
        )
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
    }
    // MARK: - Header

    private var pageHeader: some View {
        HStack(spacing: 12) {

            ZStack {
                RoundedRectangle(
                    cornerRadius: 12,
                    style: .continuous
                )
                .fill(Color.white.opacity(0.07))

                Image(systemName: page.icon)
                    .font(.system(size: 15, weight: .semibold))
                Circle()
                    .fill(
                        SmartIslandTheme
                            .color(for: page)
                            .opacity(0.16)
                    )
                    .frame(width: 28, height: 28)
            }
            .frame(width: 40, height: 40)

            VStack(alignment: .leading, spacing: 3) {
                Text(page.title)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.92))

                Text(pageSubtitle)
                    .font(.system(size: 10, weight: .regular))
                    .foregroundStyle(.white.opacity(0.38))
            }

            Spacer()

            statusBadge
        }
        .padding(.bottom, 12)
    }

    // MARK: - Content

    @ViewBuilder
    private var content: some View {
        switch page {

        case .home:
            EmptyView()

        case .ai:
            aiLayout

        case .planner:
            plannerLayout

        case .dropZone:
            dropZoneLayout

        case .controlDeck:
            controlDeckLayout

        case .timeline:
            timelineLayout
        }
    }

    // MARK: - AI

    private var aiLayout: some View {
        HStack(spacing: 12) {

            pageCard(
                title: "Conversation",
                icon: "bubble.left.and.bubble.right"
            ) {
                VStack(spacing: 10) {
                    Spacer()

                    Image(systemName: "sparkles")
                        .font(.system(size: 25))
                        .foregroundStyle(.white.opacity(0.4))

                    Text("Start a conversation")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.white.opacity(0.62))

                    Spacer()
                }
            }

            pageCard(
                title: "Recent Chats",
                icon: "clock.arrow.circlepath"
            ) {
                emptyText("No recent chats")
            }
            .frame(width: 230)
        }
    }

    // MARK: - Planner

    private var plannerLayout: some View {
        HStack(spacing: 12) {

            pageCard(
                title: "Calendar",
                icon: "calendar"
            ) {
                emptyText("Calendar will appear here")
            }

            pageCard(
                title: "Upcoming",
                icon: "bell.badge"
            ) {
                emptyText("No scheduled reminders")
            }
            .frame(width: 260)
        }
    }

    // MARK: - DropZone

    private var dropZoneLayout: some View {
        HStack(spacing: 12) {

            pageCard(
                title: "Temporary Files",
                icon: "tray.and.arrow.down"
            ) {
                VStack(spacing: 10) {
                    Spacer()

                    Image(systemName: "arrow.down.doc")
                        .font(.system(size: 27))
                        .foregroundStyle(.white.opacity(0.38))

                    Text("Drop files here")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.white.opacity(0.62))

                    Text("0 of 10 files")
                        .font(.system(size: 10))
                        .foregroundStyle(.white.opacity(0.3))

                    Spacer()
                }
            }

            pageCard(
                title: "Transfer Queue",
                icon: "arrow.left.arrow.right"
            ) {
                emptyText("No active transfers")
            }
            .frame(width: 250)
        }
    }

    // MARK: - Control Deck

    private var controlDeckLayout: some View {
        HStack(spacing: 12) {

            pageCard(
                title: "Stopwatch",
                icon: "stopwatch"
            ) {
                VStack(spacing: 10) {
                    Spacer()

                    Text("00:00.00")
                        .font(
                            .system(
                                size: 28,
                                weight: .medium,
                                design: .rounded
                            )
                        )
                        .foregroundStyle(.white.opacity(0.9))

                    Spacer()
                }
            }

            pageCard(
                title: "Quick Note",
                icon: "note.text"
            ) {
                emptyText("Write a quick note")
            }

            pageCard(
                title: "System Controls",
                icon: "slider.horizontal.3"
            ) {
                VStack(spacing: 16) {
                    controlRow(
                        icon: "sun.max.fill",
                        title: "Brightness"
                    )

                    controlRow(
                        icon: "speaker.wave.2.fill",
                        title: "Volume"
                    )
                }
                .padding(.top, 8)
            }
        }
    }

    // MARK: - Timeline

    private var timelineLayout: some View {
        HStack(spacing: 12) {

            historyColumn(
                title: "Files",
                icon: "doc.fill"
            )

            historyColumn(
                title: "Clipboard",
                icon: "doc.on.clipboard.fill"
            )

            historyColumn(
                title: "Focus",
                icon: "timer"
            )
        }
    }

    // MARK: - Reusable Cards

    private func pageCard<Content: View>(
        title: String,
        icon: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {

            HStack(spacing: 7) {
                Image(systemName: icon)
                    .font(.system(size: 11, weight: .semibold))

                Text(title)
                    .font(.system(size: 11, weight: .semibold))

                Spacer()
            }
            .foregroundStyle(.white.opacity(0.65))

            Divider()
                .overlay(Color.white.opacity(0.055))

            content()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white.opacity(0.032))
        .clipShape(
            RoundedRectangle(
                cornerRadius: 20,
                style: .continuous
            )
        )
        .overlay {
            RoundedRectangle(
                cornerRadius: 20,
                style: .continuous
            )
            .stroke(
                Color.white.opacity(0.065),
                lineWidth: 0.7
            )
        }
    }

    private func historyColumn(
        title: String,
        icon: String
    ) -> some View {
        pageCard(
            title: title,
            icon: icon
        ) {
            emptyText("No recent activity")
        }
    }

    private func controlRow(
        icon: String,
        title: String
    ) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .frame(width: 18)

            Text(title)
                .font(.system(size: 10, weight: .medium))

            Capsule()
                .fill(Color.white.opacity(0.1))
                .frame(height: 4)
        }
        .foregroundStyle(.white.opacity(0.55))
    }

    private func emptyText(
        _ text: String
    ) -> some View {
        Text(text)
            .font(.system(size: 11))
            .foregroundStyle(.white.opacity(0.34))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Page Information

    private var pageSubtitle: String {
        switch page {
        case .home:
            return ""

        case .ai:
            return "Local assistant and conversations"

        case .planner:
            return "Calendar, tasks and reminders"

        case .dropZone:
            return "Temporary storage for up to 10 files"

        case .controlDeck:
            return "Notes, timer and system controls"

        case .timeline:
            return "Recent files, clipboard and focus history"
        }
    }

    private var statusBadge: some View {
        Text("READY")
            .font(.system(size: 8, weight: .semibold))
            .tracking(0.8)
            .foregroundStyle(.white.opacity(0.42))
            .padding(.horizontal, 10)
            .frame(height: 24)
            .background {
                Capsule()
                    .fill(Color.white.opacity(0.045))
            }
    }
}
