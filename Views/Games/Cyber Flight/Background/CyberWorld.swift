import SwiftUI

struct CyberWorld: View {

    var body: some View {

        ZStack {

            CyberSky()

            CyberStars()

            CyberMoon()

            CyberSkyline()

            VStack {

                Spacer()

                CyberGround()
            }
        }
    }
}
