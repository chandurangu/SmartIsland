import SwiftUI

enum SmartIslandTheme {

    static let ai = Color.indigo
    static let planner = Color.orange
    static let dropZone = Color.cyan
    static let controls = Color.green
    static let timeline = Color.purple

    static let webcam = Color.blue
    static let calculator = Color.orange
    static let focus = Color.red
    static let games = Color.purple
    static let meeting = Color.teal
    static let coder = Color.green

    static func color(for page: WorkspacePage) -> Color {
        switch page {
        case .home:
            return .white
        case .ai:
            return ai
        case .planner:
            return planner
        case .dropZone:
            return dropZone
        case .controlDeck:
            return controls
        case .timeline:
            return timeline
        }
    }

    static func color(for tool: HomeTool) -> Color {
        switch tool {
        case .media:
            return .white
        case .webcam:
            return webcam
        case .calculator:
            return calculator
        case .pomodoro:
            return focus
        case .games:
            return games
        case .meeting:
            return meeting
        case .coder:
            return coder
        }
    }
}
