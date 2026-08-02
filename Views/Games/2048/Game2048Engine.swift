import SwiftUI
import Combine

@MainActor
final class Game2048Engine: ObservableObject {
    
    static let shared = Game2048Engine()
    
    // MARK: - Published

    @Published var board: [[Tile?]] = []

    @Published var score: Int = 0
    
    @AppStorage("game2048.bestScore")
    private var storedBestScore = 0

    @Published var bestScore = 0

    @Published var hasWon = false

    @Published var isGameOver = false

    // MARK: - Init

    init() {
        bestScore = storedBestScore
        newGame()
    }

    // MARK: - Direction

    enum Direction {
        case left
        case right
        case up
        case down
    }

    // MARK: - New Game

    func newGame() {

        score = 0
        hasWon = false
        isGameOver = false

        board = Array(
            repeating: Array(repeating: nil, count: 4),
            count: 4
        )

        spawnTile()
        spawnTile()
    }

    // MARK: - Public Move

    func move(_ direction: Direction) {

        guard !isGameOver else {
            return
        }

        var working = board

        switch direction {

        case .left:
            break

        case .right:
            working = reverseRows(working)

        case .up:
            working = transpose(working)

        case .down:
            working = transpose(reverseRows(working))
        }

        var changed = false

        for row in 0..<4 {

            let old = working[row]

            let (merged, rowChanged, gained) = mergeRow(old)

            working[row] = merged

            changed = changed || rowChanged

            score += gained
            
            if score > bestScore {
                bestScore = score
                storedBestScore = score
            }
        }

        switch direction {

        case .left:
            break

        case .right:
            working = reverseRows(working)

        case .up:
            working = transpose(working)

        case .down:
            working = reverseRows(transpose(working))
        }

        if changed {

            board = working

            spawnTile()

            checkWin()

            checkGameOver()
        }
    }

    // MARK: - Spawn

    private func spawnTile() {

        var empty: [(Int, Int)] = []

        for r in 0..<4 {

            for c in 0..<4 {

                if board[r][c] == nil {

                    empty.append((r, c))
                }
            }
        }

        guard let position = empty.randomElement() else {
            return
        }

        board[position.0][position.1] = Tile(
            value: Bool.random() ? 2 : 4
        )
    }

    // MARK: - Merge

    private func mergeRow(
        _ row: [Tile?]
    ) -> ([Tile?], Bool, Int) {

        let values = row.compactMap {
            $0?.value
        }

        var merged: [Int] = []

        var gained = 0

        var index = 0

        while index < values.count {

            if index + 1 < values.count &&
                values[index] == values[index + 1] {

                let value = values[index] * 2

                merged.append(value)

                gained += value

                index += 2

            } else {

                merged.append(values[index])

                index += 1
            }
        }

        while merged.count < 4 {

            merged.append(0)
        }

        let result = merged.map {

            $0 == 0
            ? nil
            : Tile(value: $0)
        }

        let changed = !rowsEqual(
            row,
            result
        )

        return (
            result,
            changed,
            gained
        )
    }

    // MARK: - Win

    private func checkWin() {

        for row in board {

            for tile in row {

                if tile?.value == 2048 {

                    hasWon = true
                    return
                }
            }
        }
    }

    // MARK: - Game Over

    private func checkGameOver() {

        for r in 0..<4 {

            for c in 0..<4 {

                if board[r][c] == nil {

                    return
                }
            }
        }

        for r in 0..<4 {

            for c in 0..<3 {

                if board[r][c]?.value ==
                    board[r][c + 1]?.value {

                    return
                }
            }
        }

        for c in 0..<4 {

            for r in 0..<3 {

                if board[r][c]?.value ==
                    board[r + 1][c]?.value {

                    return
                }
            }
        }

        isGameOver = true
    }

    // MARK: - Helpers

    private func transpose(
        _ matrix: [[Tile?]]
    ) -> [[Tile?]] {

        var result = matrix

        for r in 0..<4 {

            for c in 0..<4 {

                result[r][c] = matrix[c][r]
            }
        }

        return result
    }

    private func reverseRows(
        _ matrix: [[Tile?]]
    ) -> [[Tile?]] {

        matrix.map {
            Array($0.reversed())
        }
    }

    private func rowsEqual(
        _ lhs: [Tile?],
        _ rhs: [Tile?]
    ) -> Bool {

        for i in 0..<4 {

            if lhs[i]?.value != rhs[i]?.value {

                return false
            }
        }

        return true
    }
}
