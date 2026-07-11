import AppKit

struct NotchGeometry {

    static func hiddenFrame(on screen: NSScreen) -> NSRect {
        frame(
            width: IslandLayout.hiddenWidth,
            height: IslandLayout.hiddenHeight,
            on: screen
        )
    }

    static func compactFrame(on screen: NSScreen) -> NSRect {
        frame(
            width: IslandLayout.compactWidth,
            height: IslandLayout.compactHeight,
            on: screen
        )
    }

    static func expandedFrame(on screen: NSScreen) -> NSRect {
        frame(
            width: IslandLayout.expandedWidth,
            height: IslandLayout.expandedHeight,
            on: screen
        )
    }

    static func isInsideMagneticTrigger(
        mouseLocation: CGPoint,
        on screen: NSScreen
    ) -> Bool {
        let notchCenter = CGPoint(
            x: screen.frame.midX,
            y: screen.frame.maxY
        )
        
        let horizontalDistance = mouseLocation.x - notchCenter.x
        let verticalDistance = mouseLocation.y - notchCenter.y
        
        let distance = sqrt(
            horizontalDistance * horizontalDistance
            + verticalDistance * verticalDistance
        )
        
        return distance <= Interaction.magneticTriggerRadius
    }

    static func isInsideIsland(
        mouseLocation: CGPoint,
        islandFrame: NSRect
    ) -> Bool {
        let paddedFrame = islandFrame.insetBy(
            dx: -Interaction.islandExitPadding,
            dy: -Interaction.islandExitPadding
        )

        return paddedFrame.contains(mouseLocation)
    }

    private static func frame(
        width: CGFloat,
        height: CGFloat,
        on screen: NSScreen
    ) -> NSRect {

        let topInset = screen.safeAreaInsets.top

        let x = screen.frame.midX - width / 2

        let y = screen.frame.maxY
            - topInset
            - height

        return NSRect(
            x: x,
            y: y,
            width: width,
            height: height
        )
    }
}
