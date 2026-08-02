import Combine

@MainActor
final class SmartIslandState: ObservableObject {

    let navigation = NavigationState()

    let visibility = IslandVisibilityState()

    let mouse = MouseTrackingService()

    // MARK: - Games

    let game2048Engine = Game2048Engine()
}
