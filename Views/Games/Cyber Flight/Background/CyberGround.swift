import SwiftUI

struct CyberGround: View {

    var body: some View {

        Rectangle()

            .fill(

                LinearGradient(

                    colors: [

                        .cyan.opacity(0.8),

                        .blue.opacity(0.3),

                        .clear
                    ],

                    startPoint: .top,

                    endPoint: .bottom
                )
            )

            .frame(height: 4)
    }
}
