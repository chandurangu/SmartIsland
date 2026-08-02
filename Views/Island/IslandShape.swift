import SwiftUI

struct IslandShape: Shape {

    var topRadius: CGFloat
    var bottomRadius: CGFloat

    func path(in rect: CGRect) -> Path {

        let topRadius = min(
            topRadius,
            rect.width / 2,
            rect.height / 2
        )

        let bottomRadius = min(
            bottomRadius,
            rect.width / 2,
            rect.height / 2
        )

        var path = Path()

        path.move(
            to: CGPoint(
                x: rect.minX + topRadius,
                y: rect.minY
            )
        )

        // Top edge
        path.addLine(
            to: CGPoint(
                x: rect.maxX - topRadius,
                y: rect.minY
            )
        )

        // Top-right corner
        path.addQuadCurve(
            to: CGPoint(
                x: rect.maxX,
                y: rect.minY + topRadius
            ),
            control: CGPoint(
                x: rect.maxX,
                y: rect.minY
            )
        )

        // Right side
        path.addLine(
            to: CGPoint(
                x: rect.maxX,
                y: rect.maxY - bottomRadius
            )
        )

        // Bottom-right corner
        path.addQuadCurve(
            to: CGPoint(
                x: rect.maxX - bottomRadius,
                y: rect.maxY
            ),
            control: CGPoint(
                x: rect.maxX,
                y: rect.maxY
            )
        )

        // Bottom edge
        path.addLine(
            to: CGPoint(
                x: rect.minX + bottomRadius,
                y: rect.maxY
            )
        )

        // Bottom-left corner
        path.addQuadCurve(
            to: CGPoint(
                x: rect.minX,
                y: rect.maxY - bottomRadius
            ),
            control: CGPoint(
                x: rect.minX,
                y: rect.maxY
            )
        )

        // Left side
        path.addLine(
            to: CGPoint(
                x: rect.minX,
                y: rect.minY + topRadius
            )
        )

        // Top-left corner
        path.addQuadCurve(
            to: CGPoint(
                x: rect.minX + topRadius,
                y: rect.minY
            ),
            control: CGPoint(
                x: rect.minX,
                y: rect.minY
            )
        )

        path.closeSubpath()

        return path
    }
}
