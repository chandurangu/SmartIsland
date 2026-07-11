import SwiftUI

struct NotificationPanelView: View {

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {

            header

            Spacer()

            notificationContent
        }
        .padding(15)
        .background(cardBackground)
        .clipShape(cardShape)
        .overlay {
            cardShape
                .stroke(
                    Color.white.opacity(0.07),
                    lineWidth: 0.7
                )
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Text("NOTIFICATIONS")
                .font(.system(size: 9, weight: .semibold))
                .tracking(1)
                .foregroundStyle(.white.opacity(0.36))

            Spacer()

            Circle()
                .fill(Color.white.opacity(0.35))
                .frame(width: 5, height: 5)
        }
    }

    // MARK: - Notification

    private var notificationContent: some View {
        HStack(spacing: 10) {

            RoundedRectangle(
                cornerRadius: 10,
                style: .continuous
            )
            .fill(Color.white.opacity(0.07))
            .frame(width: 36, height: 36)
            .overlay {
                Image(systemName: "bell.fill")
                    .font(.system(size: 13))
                    .foregroundStyle(.white.opacity(0.55))
            }

            VStack(alignment: .leading, spacing: 3) {
                Text("No new notifications")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.84))

                Text("You’re all caught up")
                    .font(.system(size: 10))
                    .foregroundStyle(.white.opacity(0.36))
            }

            Spacer(minLength: 0)
        }
    }

    private var cardBackground: some View {
        Color.white.opacity(0.035)
    }

    private var cardShape: RoundedRectangle {
        RoundedRectangle(
            cornerRadius: 21,
            style: .continuous
        )
    }
}
