import SwiftUI
import Combine

struct GamesView: View {
    
    let onSelect: (Game) -> Void
    
    @StateObject
    private var state = GamesState()
    
    @StateObject
    private var game2048Engine = Game2048Engine()

    init(onSelect: @escaping (Game) -> Void) {
        self.onSelect = onSelect
    }
    
    var body: some View {
        
        Group {
            
            switch  state.screen {
                
            case .library:
                
                VStack(spacing: 14) {
                    
                    // MARK: - Header
                    
                    VStack(spacing: 3) {
                        
                        Image(systemName: "gamecontroller.fill")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(.white)
                            .shadow(
                                color: .white.opacity(0.15),
                                radius: 8
                            )
                        
                        Text("Arcade")
                            .font(
                                .system(
                                    size: 24,
                                    weight: .bold,
                                    design: .rounded
                                )
                            )
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [
                                        .white,
                                        .white.opacity(0.75)
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                        
                        Text("Pick up where you left off")
                            .font(
                                .system(
                                    size: 10,
                                    weight: .medium
                                )
                            )
                            .foregroundStyle(
                                .white.opacity(0.6)
                            )
                    }
                    .padding(.top, 5)
                    
                    // MARK: - Games
                    
                    HStack(spacing: 24) {
                        
                        ForEach(Game.allCases) { game in
                            
                            GameCard(game: game) {
                                
                                switch game {

                                case .game2048:

                                    withAnimation(.spring()) {
                                        state.screen = .game2048
                                    }

                                case .flappyBird:

                                    withAnimation(.spring()) {
                                        state.screen = .flappyBird
                                    }

                                default:

                                    onSelect(game)
                                }
                            }
                        }
                    }
                    
                    Spacer(minLength: 20)
                }
                .frame(
                    maxWidth: .infinity,
                    maxHeight: .infinity
                )
                .padding(.horizontal, 36)
                .padding(.vertical, 18)
                
            case .game2048:

                VStack {

                    Game2048View(
                        onBack: {
                            withAnimation(.spring()) {
                                state.screen = .library
                            }
                        },
                        engine: state.game2048Engine
                    )
                }
                .frame(
                    maxWidth: .infinity,
                    maxHeight: .infinity,
                    alignment: .center
                )
                .transition(.move(edge: .trailing))
                
            case .flappyBird:

                VStack {

                    FlappyBirdView(
                        onBack: {
                            withAnimation(.spring()) {
                                state.screen = .library
                            }
                        },
                        engine: state.flappyEngine
                    )
                }
                .frame(
                    maxWidth: .infinity,
                    maxHeight: .infinity,
                    alignment: .center
                )
                .transition(.move(edge: .trailing))
            }
        }
    }
}
