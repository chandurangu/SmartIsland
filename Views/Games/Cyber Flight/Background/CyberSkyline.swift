import SwiftUI

struct CyberSkyline: View {

    var body: some View {

        GeometryReader { geo in

            ZStack {

                // MARK: - Back Skyline

                SkylineShape(
                    heights: [
                        0.72,0.70,0.62,0.60,0.55,
                        0.48,0.45,0.38,0.42,0.36,
                        0.32,0.30
                    ]
                )
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.12, green: 0.14, blue: 0.22),
                            Color(red: 0.03, green: 0.04, blue: 0.08)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .blur(radius: 2)
                .opacity(0.45)

                // MARK: - Front Skyline

                SkylineShape(
                    heights: [
                        0.84,0.78,0.64,0.60,
                        0.92,
                        0.72,0.56,
                        0.88,
                        0.70,0.58,
                        0.76,
                        0.62
                    ]
                )
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.09, green: 0.10, blue: 0.17),
                            Color(red: 0.01, green: 0.02, blue: 0.05)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

                // MARK: - Fog

                LinearGradient(
                    colors: [
                        .clear,
                        Color.white.opacity(0.025),
                        Color.white.opacity(0.05)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 110)
                .blur(radius: 28)
                .offset(y: 55)
            }
        }
        .allowsHitTesting(false)
    }
}

struct SkylineShape: Shape {

    let heights: [CGFloat]

    func path(in rect: CGRect) -> Path {

        var path = Path()

        let width = rect.width / CGFloat(heights.count)

        path.move(to: CGPoint(x: 0, y: rect.height))

        path.addLine(
            to: CGPoint(
                x: 0,
                y: rect.height * heights[0]
            )
        )

        for index in heights.indices {

            let x = CGFloat(index) * width

            let y = rect.height * heights[index]

            path.addLine(
                to: CGPoint(x: x, y: y)
            )

            path.addLine(
                to: CGPoint(
                    x: x + width,
                    y: y
                )
            )
        }

        path.addLine(
            to: CGPoint(
                x: rect.width,
                y: rect.height
            )
        )

        path.closeSubpath()

        return path
    }
}
