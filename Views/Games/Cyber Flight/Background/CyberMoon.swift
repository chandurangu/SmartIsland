import SwiftUI

struct CyberMoon: View {

    var body: some View {

        Circle()

            .fill(.white)

            .frame(
                width: 26,
                height: 26
            )

            .shadow(
                color: .cyan.opacity(0.35),
                radius: 30
            )

            .offset(
                x: 150,
                y: -90
            )
    }
}
