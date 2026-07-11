import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {

    private let state: SmartIslandState
    private let windowManager: WindowManager

    override init() {
        let state = SmartIslandState()

        self.state = state
        self.windowManager = WindowManager(state: state)

        super.init()
    }

    private var islandController: IslandController?

    func applicationDidFinishLaunching(
        _ notification: Notification
    ) {
        NSApp.setActivationPolicy(.accessory)

        windowManager.showIsland()

        let controller = IslandController(
            windowManager: windowManager,
            state: state
        )

        islandController = controller
        controller.start()
    }

    func applicationWillTerminate(
        _ notification: Notification
    ) {
        islandController?.stop()
    }
}
