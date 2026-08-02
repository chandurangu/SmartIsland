import SwiftUI

struct HomeView: View {

    @ObservedObject var navigation: NavigationState

    var body: some View {
        HStack(
            alignment: .top,
            spacing: IslandLayout.homeColumnSpacing
        ) {

            leftColumn

            rightColumn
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
            IslandLayout.homeBottomPadding
        )
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
    }

    // MARK: - Left Column

    private var leftColumn: some View {
        VStack(spacing: IslandLayout.workspaceNavigationGap) {

            MediaCard(
                navigation: navigation
            )
            .frame(
                maxWidth: .infinity
            )
            .frame(
                height: IslandLayout.mediaCardHeight
            )

            // Navigation is drawn by IslandRootView.
            // This invisible slot prevents the media card
            // from extending behind it.
            Color.clear
                .frame(
                    height: IslandLayout.workspaceNavigationHeight
                )
        }
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
    }

    // MARK: - Right Column

    private var rightColumn: some View {
        VStack(spacing: 10) {

            ShortcutBar(
                navigation: navigation
            )
            .frame(
                height: IslandLayout.shortcutBarHeight
            )

            NotificationPanel()
                .frame(
                    maxWidth: .infinity,
                    maxHeight: .infinity
                )
        }
        .frame(
            width: IslandLayout.homeRightColumnWidth
        )
        .frame(
            maxHeight: .infinity
        )
    }
}
