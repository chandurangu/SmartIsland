import SwiftUI

struct WeatherCard: View {

    var body: some View {

        HStack {

            VStack(alignment: .leading, spacing: 6) {

                Label("28° • Hyderabad", systemImage: "cloud.sun.fill")
                    .font(.headline)

                Text("Feels like 31°")
                    .foregroundStyle(.gray)
                    .font(.subheadline)

            }

            Spacer()

            VStack(alignment: .trailing, spacing: 6) {

                Label("78%", systemImage: "battery.75")

                Text("~5h 42m remaining")
                    .font(.subheadline)
                    .foregroundStyle(.gray)

            }

        }
        .foregroundStyle(.white)
        .padding(.horizontal, 8)
        .frame(height: 70)

    }

}

#Preview {

    ZStack {

        Color.black.ignoresSafeArea()

        WeatherCard()
            .padding()

    }

}
