import SwiftUI

struct CyberSky: View {

    var body: some View {

        LinearGradient(
            colors: [
                Color(red: 0.02, green: 0.03, blue: 0.08),
                Color(red: 0.05, green: 0.07, blue: 0.15),
                Color(red: 0.09, green: 0.11, blue: 0.20)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        
        Circle()
            .fill(Color.blue.opacity(0.10))
            .frame(width: 500)
            .blur(radius: 120)
            .offset(x: -180, y: 20)

        Circle()
            .fill(Color.purple.opacity(0.08))
            .frame(width: 420)
            .blur(radius: 100)
            .offset(x: 160, y: -40)
    }
}
