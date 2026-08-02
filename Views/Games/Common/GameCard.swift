import SwiftUI

struct GameCard: View {

    let game: Game
    let action: () -> Void

    @State private var hovering = false

    var body: some View {

        Button(action: action) {

            VStack(spacing: 10) {

                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.white.opacity(0.06))
                    .overlay {

                        Image(systemName: game.icon)
                            .font(.system(size: 22, weight: .medium))
                    }
                    .frame(width: 56, height: 56)

                Text(game.title)
                        .font(.system(size: 12, weight: .semibold))
                
            }
            .frame(width: 80, height: 80)
            .scaleEffect(hovering ? 1.05 : 1)
            .animation(
                .spring(
                    response: 0.28,
                    dampingFraction: 0.75
                ),
                value: hovering
            )
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            self.hovering = hovering
        }
    }
    
}
