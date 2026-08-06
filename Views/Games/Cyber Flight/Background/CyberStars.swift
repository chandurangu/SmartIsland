import SwiftUI

struct Star: Identifiable {

    let id = UUID()

    let x: CGFloat
    let y: CGFloat
    let size: CGFloat
    let opacity: Double
}

struct CyberStars: View {

    @State
    private var stars: [Star] = []

    var body: some View {

        GeometryReader { geo in

            ZStack {

                ForEach(stars) { star in

                    Circle()
                        .fill(Color.white.opacity(star.opacity))
                        .frame(
                            width: star.size,
                            height: star.size
                        )
                        .position(
                            x: star.x,
                            y: star.y
                        )
                }
            }
            .onAppear {

                guard stars.isEmpty else {
                    return
                }

                stars = (0..<40).map { _ in

                    Star(

                        x: CGFloat.random(
                            in: 0...geo.size.width
                        ),

                        y: CGFloat.random(
                            in: 0...90
                        ),

                        size: CGFloat.random(
                            in: 1...2
                        ),

                        opacity: Double.random(
                            in: 0.4...1
                        )
                    )
                }
            }
        }
    }
}
