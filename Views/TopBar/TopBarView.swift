import SwiftUI

struct TopBarView: View {

    @ObservedObject var navigation: NavigationState

    var body: some View {
        HStack(spacing: 14) {

            ZStack {
                Button {
                    navigation.openAIFromTopBar()
                } label: {
                    ZStack {
                        Circle()
                            .fill(
                                navigation.selectedPage == .ai
                                ? SmartIslandTheme.ai.opacity(0.18)
                                : Color.white.opacity(0.92)
                            )

                        Image(systemName: "sparkles")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(
                                navigation.selectedPage == .ai
                                ? SmartIslandTheme.ai
                                : Color.black
                            )
                    }
                    .frame(width: 36, height: 36)
                    .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .help("Open AI Chat")
            }

            VStack(alignment: .leading, spacing: 1) {
                Text("SATURDAY")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(.secondary)

                Text("11 JUL")
                    .font(.system(size: 12, weight: .bold))
            }

            Rectangle()
                .fill(Color.white.opacity(0.18))
                .frame(width: 1, height: 26)

            Text("12:20 AM")
                .font(.system(size: 15, weight: .bold, design: .rounded))

            Spacer()

            Button {
                navigation.returnHome()
            } label: {
                ZStack {
                    if navigation.selectedPage == .home {
                        Circle()
                            .fill(Color.white.opacity(0.13))
                            .frame(width: 30, height: 30)
                    }

                    Image(
                        systemName: navigation.selectedPage == .home
                        ? "house.fill"
                        : "house"
                    )
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(
                        navigation.selectedPage == .home
                        ? Color.white
                        : Color.white.opacity(0.52)
                    )
                }
                .frame(width: 32, height: 32)
                .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .help("Return to Home")

            HStack(spacing: 6) {
                Image(systemName: "battery.100")
                    .font(.system(size: 18))

                Text("78%")
                    .font(.system(size: 12, weight: .semibold))
            }

            Image(systemName: "gearshape.fill")
                .font(.system(size: 17))
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 12)
    }
}
