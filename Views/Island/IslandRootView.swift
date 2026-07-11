import SwiftUI

struct IslandRootView: View {

    @ObservedObject private var visibility: IslandVisibilityState
    @ObservedObject private var navigation: NavigationState

    init(state: SmartIslandState) {
        self.visibility = state.visibility
        self.navigation = state.navigation
    }

    private var currentCornerRadius: CGFloat {
        switch visibility.visibility {

        case .hidden:
            return IslandLayout.hiddenHeight / 2

        case .compact:
            return IslandLayout.compactHeight / 2

        case .expanded:
            return 32
        }
    }

    var body: some View {
        ZStack {
            islandBackground

            switch visibility.visibility {

            case .hidden:
                EmptyView()

            case .compact:
                TopBarView(
                    navigation: navigation
                )
                    .padding(.horizontal, 20)

            case .expanded:
                expandedContent
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .clipShape(islandShape)
        .overlay {
            islandShape
                .stroke(
                    Color.white.opacity(0.08),
                    lineWidth: 0.7
                )
        }
    }




    // MARK: - Expanded Content

    // MARK: - Expanded Content

    private var expandedContent: some View {
        VStack(spacing: 0) {

            TopBarView(
                navigation: navigation
            )
            .frame(height: 68)
            .padding(.horizontal, 20)

            Rectangle()
                .fill(Color.white.opacity(0.06))
                .frame(height: 0.7)
                .padding(.horizontal, 20)

            ZStack(alignment: .bottomLeading) {

                // Sliding whole-window content
                ZStack {
                    selectedWorkspacePage
                        .id(navigation.selectedPage)
                        .transition(workspaceTransition)
                }
                .frame(
                    maxWidth: .infinity,
                    maxHeight: .infinity
                )
                .clipped()
                .animation(
                    .spring(
                        response: 0.44,
                        dampingFraction: 0.90
                    ),
                    value: navigation.selectedPage
                )

                // Fixed navigation — does not move with slides
                WorkspaceNavigation(
                    navigation: navigation
                )
                .frame(
                    width: IslandLayout.workspaceNavigationWidth,
                    height: IslandLayout.workspaceNavigationHeight
                )
                .padding(
                    .leading,
                    IslandLayout.homeHorizontalPadding
                )
                .padding(
                    .bottom,
                    IslandLayout.homeBottomPadding
                )
                .zIndex(100)
            }
            .frame(
                maxWidth: .infinity,
                maxHeight: .infinity
            )
        }
    }

    // MARK: - Workspace Pages

    @ViewBuilder
    private var selectedWorkspacePage: some View {
        switch navigation.selectedPage {

        case .home:
            FirstWindowView(
                navigation: navigation
            )

        case .ai:
            AIWorkspaceView(
                navigation: navigation
            )

        case .planner:
            WorkspacePageView(
                page: .planner
            )

        case .dropZone:
            WorkspacePageView(
                page: .dropZone
            )

        case .controlDeck:
            WorkspacePageView(
                page: .controlDeck
            )

        case .timeline:
            WorkspacePageView(
                page: .timeline
            )
        }
    }

    // MARK: - Temporary Workspace Page

    private func workspacePlaceholder(
        page: WorkspacePage,
        description: String
    ) -> some View {
        VStack(spacing: 18) {

            HStack {
                Button {
                    navigation.returnHome()
                } label: {
                    HStack(spacing: 7) {
                        Image(systemName: "chevron.left")

                        Text("Home")
                    }
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.65))
                    .padding(.horizontal, 12)
                    .frame(height: 36)
                    .background {
                        Capsule()
                            .fill(Color.white.opacity(0.06))
                    }
                }
                .buttonStyle(.plain)

                Spacer()
            }

            Spacer()

            Image(systemName: page.icon)
                .font(.system(size: 34, weight: .medium))
                .foregroundStyle(.white.opacity(0.55))

            Text(page.title)
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(.white.opacity(0.92))

            Text(description)
                .font(.system(size: 13))
                .foregroundStyle(.white.opacity(0.42))

            Spacer()
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Background

    private var islandBackground: some View {
        ZStack {
            Color.black

            LinearGradient(
                colors: [
                    Color.white.opacity(0.04),
                    Color.white.opacity(0.012),
                    Color.clear
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }

    private var islandShape: RoundedRectangle {
        RoundedRectangle(
            cornerRadius: currentCornerRadius,
            style: .continuous
        )
    }
    private var workspaceTransition: AnyTransition {

        let insertionEdge: Edge =
            navigation.workspaceDirection > 0
            ? .trailing
            : .leading

        let removalEdge: Edge =
            navigation.workspaceDirection > 0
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
}
