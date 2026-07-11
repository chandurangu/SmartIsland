import Combine

@MainActor
final class SmartIslandState: ObservableObject {

    let navigation = NavigationState()

    let visibility = IslandVisibilityState()

    let mouse = MouseTrackingService()

}
