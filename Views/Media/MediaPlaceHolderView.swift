import SwiftUI

struct MediaPlaceholderView: View {

    var body: some View {
        VStack(spacing: 0) {

            mediaHeader

            Spacer()

            mediaInformation

            Spacer()

            mediaControls
        }
        .padding(20)
    }

    // MARK: - Header

    private var mediaHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text("NOW PLAYING")
                    .font(.system(size: 10, weight: .semibold))
                    .tracking(1.2)
                    .foregroundStyle(.white.opacity(0.38))

                Text("Media")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.92))
            }

            Spacer()

            Image(systemName: "speaker.wave.2")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(.white.opacity(0.48))
        }
    }

    // MARK: - Information

    private var mediaInformation: some View {
        HStack(spacing: 18) {

            RoundedRectangle(
                cornerRadius: 18,
                style: .continuous
            )
            .fill(Color.white.opacity(0.07))
            .frame(width: 104, height: 104)
            .overlay {
                Image(systemName: "music.note")
                    .font(.system(size: 30, weight: .medium))
                    .foregroundStyle(.white.opacity(0.34))
            }

            VStack(alignment: .leading, spacing: 7) {
                Text("Nothing Playing")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.92))
                    .lineLimit(1)

                Text("Play something from your Mac")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundStyle(.white.opacity(0.42))
                    .lineLimit(1)

                progressBar
                    .padding(.top, 10)
            }

            Spacer(minLength: 0)
        }
    }

    // MARK: - Progress

    private var progressBar: some View {
        VStack(spacing: 6) {
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.1))

                    Capsule()
                        .fill(Color.white.opacity(0.55))
                        .frame(width: geometry.size.width * 0.28)
                }
            }
            .frame(height: 3)

            HStack {
                Text("0:00")
                Spacer()
                Text("0:00")
            }
            .font(.system(size: 9, weight: .medium))
            .foregroundStyle(.white.opacity(0.3))
        }
    }

    // MARK: - Controls

    private var mediaControls: some View {
        HStack(spacing: 30) {
            mediaButton(icon: "backward.fill", size: 14)

            mediaButton(icon: "play.fill", size: 18)
                .frame(width: 42, height: 42)
                .background {
                    Circle()
                        .fill(Color.white.opacity(0.1))
                }

            mediaButton(icon: "forward.fill", size: 14)
        }
    }

    private func mediaButton(
        icon: String,
        size: CGFloat
    ) -> some View {
        Button {
            // Real controls will be added later.
        } label: {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white.opacity(0.82))
                .contentTransition(.symbolEffect(.replace))
                .frame(width: 34, height: 34)
        }
        .buttonStyle(.plain)
    }
}
