import AppKit

struct NotchGeometry {

    static func hiddenFrame(
        on screen: NSScreen
    ) -> NSRect {

        frame(
            width: IslandLayout.hiddenWidth,
            height: IslandLayout.hiddenHeight,
            on: screen
        )
    }

    static func compactFrame(
        on screen: NSScreen
    ) -> NSRect {

        frame(
            width: IslandLayout.compactWidth,
            height: IslandLayout.compactHeight,
            on: screen
        )
    }

    static func expandedFrame(
        on screen: NSScreen
    ) -> NSRect {

        frame(
            width: IslandLayout.expandedWidth,
            height: IslandLayout.expandedHeight,
            on: screen
        )
    }

    static func isInsideMagneticTrigger(
        mouseLocation: NSPoint,
        on screen: NSScreen
    ) -> Bool {

        triggerFrame(on: screen).contains(mouseLocation)
    }

    static func isInsideIsland(
        mouseLocation: CGPoint,
        islandFrame: NSRect
    ) -> Bool {

        islandFrame
            .insetBy(
                dx: -Interaction.islandExitPadding,
                dy: -Interaction.islandExitPadding
            )
            .contains(mouseLocation)
    }

    private static func frame(
        width: CGFloat,
        height: CGFloat,
        on screen: NSScreen
    ) -> NSRect {

        let topInset = screen.safeAreaInsets.top

        return NSRect(
            x: screen.frame.midX - width / 2,
            y: screen.frame.maxY - topInset - height,
            width: width,
            height: height
        )
    }

    static func triggerFrame(
        on screen: NSScreen
    ) -> NSRect {

        // Build the trigger from the compact island,
        // not the tiny hidden capsule.
        let island = compactFrame(on: screen)

        return island.insetBy(
            dx: -18,
            dy: -12
        )
    }
    static func isInsideTrigger(
        _ mouseLocation: NSPoint,
        on screen: NSScreen
    ) -> Bool {

        let triggerWidth: CGFloat = 200
        let triggerHeight: CGFloat = 46

        let triggerFrame = NSRect(
            x: screen.frame.midX - triggerWidth / 2,
            y: screen.frame.maxY - triggerHeight + 12,
            width: triggerWidth,
            height: triggerHeight
        )
        return triggerFrame.contains(mouseLocation)
    }
}
