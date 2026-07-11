import SwiftUI

enum PixelPetMood {
    case idle
    case alert
    case happy
    case sleepy
}

struct PixelPet: View {

    let mood: PixelPetMood

    @State private var isBlinking = false
    @State private var bounceOffset: CGFloat = 0

    var body: some View {
        VStack(spacing: 4) {

            HStack(spacing: 4) {
                pixelBlock
                pixelBlock
            }

            HStack(spacing: 6) {
                leftEye
                rightEye
            }

            mouth
        }
        .padding(10)
        .offset(y: bounceOffset)
        .onAppear {
            startBlinking()

            if mood == .alert {
                bounce()
            }
        }
        .onChange(of: mood) { _, newMood in
            if newMood == .alert {
                bounce()
            }
        }
    }

    private var leftEye: some View {
        Rectangle()
            .fill(Color.white.opacity(0.88))
            .frame(
                width: 5,
                height: isBlinking ? 1 : 5
            )
    }

    private var rightEye: some View {
        Rectangle()
            .fill(Color.white.opacity(0.88))
            .frame(
                width: 5,
                height: isBlinking ? 1 : 5
            )
    }

    @ViewBuilder
    private var mouth: some View {
        switch mood {

        case .idle:
            HStack(spacing: 2) {
                pixelBlock
                pixelBlock
                pixelBlock
            }

        case .alert:
            Rectangle()
                .fill(Color.white.opacity(0.7))
                .frame(width: 7, height: 7)

        case .happy:
            HStack(spacing: 2) {
                Rectangle()
                    .fill(Color.white.opacity(0.65))
                    .frame(width: 5, height: 3)

                Rectangle()
                    .fill(Color.white.opacity(0.65))
                    .frame(width: 5, height: 5)

                Rectangle()
                    .fill(Color.white.opacity(0.65))
                    .frame(width: 5, height: 3)
            }

        case .sleepy:
            Rectangle()
                .fill(Color.white.opacity(0.45))
                .frame(width: 14, height: 2)
        }
    }

    private var pixelBlock: some View {
        Rectangle()
            .fill(Color.white.opacity(0.58))
            .frame(width: 6, height: 6)
    }

    private func startBlinking() {
        Timer.scheduledTimer(
            withTimeInterval: 3.5,
            repeats: true
        ) { _ in
            withAnimation(.easeInOut(duration: 0.12)) {
                isBlinking = true
            }

            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.16
            ) {
                withAnimation(.easeInOut(duration: 0.12)) {
                    isBlinking = false
                }
            }
        }
    }

    private func bounce() {
        withAnimation(.spring(response: 0.22, dampingFraction: 0.45)) {
            bounceOffset = -6
        }

        DispatchQueue.main.asyncAfter(
            deadline: .now() + 0.18
        ) {
            withAnimation(.spring(response: 0.28, dampingFraction: 0.58)) {
                bounceOffset = 0
            }
        }
    }
}
