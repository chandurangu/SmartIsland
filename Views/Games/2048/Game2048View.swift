import SwiftUI
import Combine

struct Game2048View: View {

    let onBack: () -> Void

    @ObservedObject
        var engine: Game2048Engine

    @FocusState
    private var keyboardFocused: Bool

    private let columns = Array(
        repeating: GridItem(.flexible(), spacing: 8),
        count: 4
    )

    var body: some View {

        VStack(spacing: 10) {

            HStack {

                Button(action: onBack) {
                    Label("Back", systemImage: "chevron.left")
                }
                .buttonStyle(.plain)

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {

                    Text("Score \(engine.score)")
                        .font(.headline)

                    Text("Best \(engine.bestScore)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .offset(x: -30)
                .padding(.trailing, 12)
            }
            .padding(.horizontal, 6)

            HStack {

                Spacer(minLength: 6)

                boardView

                Spacer()

                dPad

                Spacer(minLength: 6)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .focusable()
        .focusEffectDisabled()
        .focused($keyboardFocused)
        .onAppear {
            keyboardFocused = true
        }
        .onKeyPress(.upArrow) {
            DispatchQueue.main.async {
                engine.move(.up)
            }
            return .handled
        }
        .onKeyPress(.downArrow) {
            DispatchQueue.main.async {
                engine.move(.down)
            }
            return .handled
        }
        .onKeyPress(.leftArrow) {
            DispatchQueue.main.async {
                engine.move(.left)
            }
            return .handled
        }
        .onKeyPress(.rightArrow) {
            DispatchQueue.main.async {
                engine.move(.right)
            }
            return .handled
        }
    }

    // MARK: Board

    private var boardView: some View {

        GeometryReader { geometry in

            let boardSize = min(
                geometry.size.width,
                geometry.size.height
            )

            let tileSize = (boardSize - 24) / 4

            LazyVGrid(
                columns: columns,
                spacing: 8
            ) {

                ForEach(0..<16, id: \.self) { index in

                    let row = index / 4
                    let column = index % 4

                    tileView(
                        engine.board[row][column],
                        size: tileSize
                    )
                }
            }
            .frame(
                width: boardSize,
                height: boardSize
            )
        }
        .frame(
            width: 188,
            height: 188
        )
        .padding(8)
        .background(Color.white.opacity(0.07))
        .overlay {

            RoundedRectangle(cornerRadius: 18)
                .stroke(
                    Color.white.opacity(0.12),
                    lineWidth: 1
                )
        }
        .clipShape(
            RoundedRectangle(cornerRadius: 18)
        )
    }

    // MARK: Controls

    private var dPad: some View {

        VStack(spacing: 6) {

            Button {
                engine.move(.up)
            } label: {
                controlButton("arrow.up")
            }

            HStack(spacing: 6) {

                Button {
                    engine.move(.left)
                } label: {
                    controlButton("arrow.left")
                }

                Circle()
                    .fill(.white.opacity(0.08))
                    .frame(width: 36, height: 36)

                Button {
                    engine.move(.right)
                } label: {
                    controlButton("arrow.right")
                }
            }

            Button {
                engine.move(.down)
            } label: {
                controlButton("arrow.down")
            }

            Button {
                engine.newGame()
            } label: {
                controlButton("arrow.clockwise")
            }
            .padding(.top, 6)
        }
    }

    @ViewBuilder
    private func tileView(
        _ tile: Tile?,
        size: CGFloat
    ) -> some View {

        RoundedRectangle(
            cornerRadius: 14,
            style: .continuous
        )
        .fill(tileColor(tile))
        .frame(
            width: size,
            height: size
        )
        .overlay {

            if let tile {

                Text("\(tile.value)")
                    .font(
                        .system(
                            size: size * 0.32,
                            weight: .bold
                        )
                    )
                    .foregroundStyle(.white)
            }
        }
    }

    private func tileColor(
        _ tile: Tile?
    ) -> Color {

        guard let value = tile?.value else {
            return Color(red: 0.18, green: 0.18, blue: 0.20)
        }

        switch value {

        case 2:
            return Color(red: 0.32, green: 0.32, blue: 0.36)

        case 4:
            return Color(red: 0.42, green: 0.42, blue: 0.46)

        case 8:
            return .orange

        case 16:
            return Color(red: 0.93, green: 0.45, blue: 0.18)

        case 32:
            return Color(red: 0.91, green: 0.33, blue: 0.18)

        case 64:
            return .red

        case 128:
            return .yellow

        case 256:
            return .green

        case 512:
            return .mint

        case 1024:
            return .blue

        case 2048:
            return .purple

        default:
            return .black
        }
    }

    @ViewBuilder
    private func controlButton(
        _ icon: String
    ) -> some View {

        Image(systemName: icon)
            .font(.headline.weight(.bold))
            .frame(width: 40, height: 40)
            .background(Color.white.opacity(0.08))
            .clipShape(
                RoundedRectangle(cornerRadius: 12)
            )
    }
}
