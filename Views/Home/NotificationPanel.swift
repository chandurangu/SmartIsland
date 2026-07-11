import SwiftUI

struct NotificationPanel: View {

    private let notifications: [IslandNotificationItem] = [
        IslandNotificationItem(
            appName: "SmartIsland",
            title: "No new notifications",
            message: "You’re all caught up",
            icon: "bell.fill",
            time: "Now"
        )
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {

            weatherAndPetHeader

            notificationSectionHeader

            notificationList
                .frame(
                    maxWidth: .infinity,
                    maxHeight: .infinity,
                    alignment: .top
                )
        }
        .padding(12)
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
        .background(panelBackground)
        .clipShape(panelShape)
        .overlay {
            panelShape
                .stroke(
                    Color.white.opacity(0.07),
                    lineWidth: 0.7
                )
        }
    }
    // MARK: - Pet + Fixed Weather

    private var weatherAndPetHeader: some View {
        HStack(spacing: 10) {

            petContainer

            weatherCard
                .frame(
                    maxWidth: .infinity
                )
        }
        .frame(height: 66)
    }

    private var petContainer: some View {
        ZStack {
            RoundedRectangle(
                cornerRadius: 15,
                style: .continuous
            )
            .fill(Color.white.opacity(0.035))

            PixelPet(
                mood: notifications.isEmpty
                ? .sleepy
                : .idle
            )
        }
        .frame(
            width: 66,
            height: 66
        )
        .overlay {
            RoundedRectangle(
                cornerRadius: 15,
                style: .continuous
            )
            .stroke(
                Color.white.opacity(0.13),
                lineWidth: 0.8
            )
        }
    }

    private var weatherCard: some View {
        HStack(spacing: 11) {

            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.055))

                Image(
                    systemName: "cloud.sun.fill"
                )
                .font(
                    .system(
                        size: 17,
                        weight: .medium
                    )
                )
                .foregroundStyle(
                    .white.opacity(0.74)
                )
            }
            .frame(
                width: 40,
                height: 40
            )

            VStack(
                alignment: .leading,
                spacing: 3
            ) {
                Text("WEATHER")
                    .font(
                        .system(
                            size: 8,
                            weight: .semibold
                        )
                    )
                    .tracking(0.9)
                    .foregroundStyle(
                        .white.opacity(0.34)
                    )

                HStack(
                    alignment: .firstTextBaseline,
                    spacing: 5
                ) {
                    Text("--°")
                        .font(
                            .system(
                                size: 18,
                                weight: .semibold,
                                design: .rounded
                            )
                        )
                        .foregroundStyle(
                            .white.opacity(0.9)
                        )

                    Text("Hyderabad")
                        .font(
                            .system(
                                size: 10,
                                weight: .medium
                            )
                        )
                        .foregroundStyle(
                            .white.opacity(0.48)
                        )
                }

                Text("Live weather will appear here")
                    .font(
                        .system(size: 8)
                    )
                    .foregroundStyle(
                        .white.opacity(0.29)
                    )
                    .lineLimit(1)
            }

            Spacer()
        }
        .padding(.horizontal, 12)
        .frame(height: 66)
        .background {
            RoundedRectangle(
                cornerRadius: 15,
                style: .continuous
            )
            .fill(Color.white.opacity(0.025))
        }
        .overlay {
            RoundedRectangle(
                cornerRadius: 15,
                style: .continuous
            )
            .stroke(
                Color.white.opacity(0.055),
                lineWidth: 0.7
            )
        }
    }

    // MARK: - Notification Header

    private var notificationSectionHeader: some View {
        HStack {
            Text("NOTIFICATIONS")
                .font(
                    .system(
                        size: 8,
                        weight: .semibold
                    )
                )
                .tracking(1)
                .foregroundStyle(
                    .white.opacity(0.34)
                )

            Spacer()

            Text("\(notifications.count)")
                .font(
                    .system(
                        size: 8,
                        weight: .semibold
                    )
                )
                .foregroundStyle(
                    .white.opacity(0.45)
                )
                .frame(
                    width: 20,
                    height: 20
                )
                .background {
                    Circle()
                        .fill(
                            Color.white.opacity(0.055)
                        )
                }
        }
        .padding(.horizontal, 2)
    }

    // MARK: - Notifications

    private var notificationList: some View {
        ScrollView {
            LazyVStack(spacing: 7) {
                ForEach(notifications) { item in
                    notificationRow(item)
                }

                Color.clear
                    .frame(height: 1)
            }
            .frame(
                maxWidth: .infinity,
                alignment: .top
            )
        }
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
        .scrollIndicators(.hidden)
    }
    private func notificationRow(
        _ item: IslandNotificationItem
    ) -> some View {
        HStack(spacing: 10) {

            RoundedRectangle(
                cornerRadius: 10,
                style: .continuous
            )
            .fill(
                Color.white.opacity(0.05)
            )
            .frame(
                width: 36,
                height: 36
            )
            .overlay {
                Image(systemName: item.icon)
                    .font(
                        .system(
                            size: 12,
                            weight: .medium
                        )
                    )
                    .foregroundStyle(
                        .white.opacity(0.57)
                    )
            }

            VStack(
                alignment: .leading,
                spacing: 2
            ) {
                HStack {
                    Text(item.title)
                        .font(
                            .system(
                                size: 10,
                                weight: .semibold
                            )
                        )
                        .foregroundStyle(
                            .white.opacity(0.82)
                        )
                        .lineLimit(1)

                    Spacer()

                    Text(item.time)
                        .font(
                            .system(size: 7)
                        )
                        .foregroundStyle(
                            .white.opacity(0.28)
                        )
                }

                Text(item.message)
                    .font(
                        .system(size: 9)
                    )
                    .foregroundStyle(
                        .white.opacity(0.36)
                    )
                    .lineLimit(2)
            }
        }
        .padding(9)
        .frame(
            maxWidth: .infinity
        )
        .background {
            RoundedRectangle(
                cornerRadius: 13,
                style: .continuous
            )
            .fill(
                Color.white.opacity(0.022)
            )
        }
        .overlay {
            RoundedRectangle(
                cornerRadius: 13,
                style: .continuous
            )
            .stroke(
                Color.white.opacity(0.035),
                lineWidth: 0.6
            )
        }
    }

    // MARK: - Styling

    private var panelBackground: some View {
        ZStack {
            Color.white.opacity(0.032)

            LinearGradient(
                colors: [
                    Color.white.opacity(0.016),
                    Color.clear
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }

    private var panelShape: RoundedRectangle {
        RoundedRectangle(
            cornerRadius: 22,
            style: .continuous
        )
    }
}

private struct IslandNotificationItem: Identifiable {

    let id = UUID()

    let appName: String
    let title: String
    let message: String
    let icon: String
    let time: String
}
