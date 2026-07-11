import SwiftUI

struct WorkspaceNavigation: View {

    @ObservedObject var navigation: NavigationState

    @State private var hoveredPage: WorkspacePage?

    private let launchPages: [WorkspacePage] = [
        .ai,
        .planner,
        .dropZone,
        .controlDeck,
        .timeline
    ]

    private var hasTemporaryPages: Bool {
        navigation.openWorkspacePages.count > 1
    }

    var body: some View {
        ZStack {

            launchButtons
                .padding(
                    .bottom,
                    hasTemporaryPages ? 11 : 0
                )

            if hasTemporaryPages {
                VStack {
                    Spacer()

                    workspaceDots
                        .frame(height: 8)
                        .padding(.bottom, 3)
                }
                .transition(.opacity)
            }
        }
        .padding(.horizontal, 7)
        .padding(.vertical, 5)
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
        .background {
            navigationBackground
        }
        .clipShape(containerShape)
        .overlay {
            containerShape
                .stroke(
                    Color.white.opacity(0.065),
                    lineWidth: 0.7
                )
        }
        .animation(
            .easeOut(duration: 0.18),
            value: navigation.openWorkspacePages.count
        )
    }

    // MARK: - Launch Buttons

    private var launchButtons: some View {
        HStack(spacing: 3) {
            ForEach(launchPages) { page in
                launchButton(page)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func launchButton(
        _ page: WorkspacePage
    ) -> some View {

        let isHovered = hoveredPage == page
        let isSelected = navigation.selectedPage == page
        let isOpen = navigation.openWorkspacePages.contains(page)

        return Button {
            navigation.openPage(page)
        } label: {
            VStack(spacing: 4) {

                ZStack {
                    if isSelected {
                        Circle()
                            .fill(Color.white.opacity(0.12))
                            .frame(width: 28, height: 28)
                    } else if isHovered {
                        Circle()
                            .fill(Color.white.opacity(0.06))
                            .frame(width: 28, height: 28)
                    }

                    Image(systemName: page.icon)
                        .font(
                            .system(
                                size: 12,
                                weight: .semibold
                            )
                        )
                        .foregroundStyle(
                            isSelected
                            ? Color.white
                            : Color.white.opacity(
                                isOpen || isHovered ? 0.78 : 0.42
                            )
                        )
                        .scaleEffect(isHovered ? 1.08 : 1)
                }
                .frame(height: 28)

                Text(shortTitle(page))
                    .font(.system(size: 8, weight: .medium))
                    .foregroundStyle(
                        isSelected
                        ? Color.white.opacity(0.92)
                        : Color.white.opacity(
                            isOpen || isHovered ? 0.65 : 0.36
                        )
                    )
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            withAnimation(.easeOut(duration: 0.14)) {
                hoveredPage = hovering ? page : nil
            }
        }
        .help(helpText(page))
    }

    // MARK: - Dynamic Dots

    private var workspaceDots: some View {
        MacPageDots(
            items: navigation.openWorkspacePages,
            selectedItem: navigation.selectedPage,
            selectItem: { page in
                navigation.selectPage(page)
            },
            closeItem: { page in
                navigation.closePage(page)
            },
            canClose: { page in
                page != .home
            }
        )
        .frame(height: 10)
    }

    // MARK: - Titles

    private func shortTitle(
        _ page: WorkspacePage
    ) -> String {
        switch page {
        case .home:
            return "Home"

        case .ai:
            return "AI"

        case .planner:
            return "Planner"

        case .dropZone:
            return "Drop"

        case .controlDeck:
            return "Controls"

        case .timeline:
            return "History"
        }
    }

    private func helpText(
        _ page: WorkspacePage
    ) -> String {
        switch page {
        case .home:
            return "Return to Home"

        case .ai:
            return "Open AI Chat"

        case .planner:
            return "Open Calendar and Scheduling"

        case .dropZone:
            return "Open Temporary File Storage"

        case .controlDeck:
            return "Open Control Deck"

        case .timeline:
            return "Open Activity History"
        }
    }

    // MARK: - Styling

    private var navigationBackground: some View {
        ZStack {
            Color.white.opacity(0.032)

            LinearGradient(
                colors: [
                    Color.white.opacity(0.025),
                    Color.clear
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }

    private var containerShape: RoundedRectangle {
        RoundedRectangle(
            cornerRadius: 20,
            style: .continuous
        )
    }
}
