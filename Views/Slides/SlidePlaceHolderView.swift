import SwiftUI

struct SlidePlaceholderView: View {

    let title: String
    let subtitle: String
    let icon: String

    var body: some View {
        VStack(spacing: 14) {

            Image(systemName: icon)
                .font(.system(size: 30, weight: .medium))
                .foregroundStyle(.white.opacity(0.55))

            VStack(spacing: 5) {
                Text(title)
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.92))

                Text(subtitle)
                    .font(.system(size: 12, weight: .regular))
                    .foregroundStyle(.white.opacity(0.4))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
