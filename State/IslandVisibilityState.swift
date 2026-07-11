import Combine

enum IslandVisibility {
    case hidden
    case compact
    case expanded
}

@MainActor
final class IslandVisibilityState: ObservableObject {

    @Published var visibility: IslandVisibility = .hidden

    func showCompact() {
        visibility = .compact
    }

    func showExpanded() {
        visibility = .expanded
    }

    func hide() {
        visibility = .hidden
    }
}
