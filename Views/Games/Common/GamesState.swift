import SwiftUI
import Combine

@MainActor
final class GamesState: ObservableObject {

    @Published var screen: GamesScreen = .library

    let game2048Engine = Game2048Engine()
    
    enum GamesScreen {
        case library
        case game2048
    }
}
