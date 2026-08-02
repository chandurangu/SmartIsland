import SwiftUI

enum IslandLayout {

    // MARK: - Window Sizes

    static let hiddenWidth: CGFloat = 170
    static let hiddenHeight: CGFloat = 10

    static let compactWidth: CGFloat = 520
    static let compactHeight: CGFloat = 68

    static let expandedWidth: CGFloat = 920
    static let expandedHeight: CGFloat = 410

    static let mediaCardHeight: CGFloat = 250

    // MARK: - Shape

    static let compactCornerRadius: CGFloat = 34
    static let expandedCornerRadius: CGFloat = 30

    // MARK: - Spacing

    static let horizontalPadding: CGFloat = 20
    static let topBarHeight: CGFloat = 60
    static let dockHeight: CGFloat = 68

    static let contentHorizontalPadding: CGFloat = 18
    static let contentVerticalPadding: CGFloat = 16

    // MARK: - Home Workspace Layout

    static let homeHorizontalPadding: CGFloat = 16
    static let homeTopPadding: CGFloat = 12
    static let homeBottomPadding: CGFloat = 12

    static let homeColumnSpacing: CGFloat = 14

    // Increased from 390
    static let homeRightColumnWidth: CGFloat = 410

    static let shortcutBarHeight: CGFloat = 64

    static let workspaceNavigationHeight: CGFloat = 58
    static let workspaceNavigationGap: CGFloat = 12

    static var workspaceNavigationWidth: CGFloat {
        expandedWidth
        - (homeHorizontalPadding * 2)
        - homeColumnSpacing
        - homeRightColumnWidth
    }

    static var workspaceReservedHeight: CGFloat {
        workspaceNavigationHeight
        + workspaceNavigationGap
        + homeBottomPadding
    }
}
