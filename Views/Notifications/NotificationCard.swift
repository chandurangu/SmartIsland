import SwiftUI

struct NotificationCard: View {

    var body: some View {

        HStack(spacing: 18) {

            Text("🐱")
                .font(.system(size: 52))

            VStack(alignment: .leading, spacing: 4) {

                Text("No notifications")
                    .font(.headline)

                Text("Pixel Pet is relaxing...")
                    .foregroundStyle(.gray)

            }

            Spacer()

            Text("2 min")
                .font(.caption)
                .foregroundStyle(.gray)

        }
        .foregroundStyle(.white)
        .padding(.horizontal, 8)
        .frame(height: 100)

    }

}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        NotificationCard()
            .padding()
    }
}
