import SwiftUI

struct FirstWindowView: View {

    @ObservedObject var navigation: NavigationState

    var body: some View {
        HomeView(
            navigation: navigation
        )
    }
}
