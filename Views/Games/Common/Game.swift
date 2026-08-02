import SwiftUI

enum Game: String, CaseIterable, Identifiable {

    case game2048
    case flappyBird
    case snake
    case tetris

    var id: String { rawValue }

    var title: String {
        switch self {
        case .game2048:
            return "2048"

        case .flappyBird:
            return "Flappy Bird"

        case .snake:
            return "Snake"

        case .tetris:
            return "Tetris"
        }
    }

    var icon: String {
        switch self {
        case .game2048:
            return "square.grid.2x2.fill"

        case .flappyBird:
            return "bird.fill"

        case .snake:
            return "scribble.variable"

        case .tetris:
            return "square.3.layers.3d.down.right"
        }
    }
}
