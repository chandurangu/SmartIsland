import SwiftUI

struct PixelPetCardView: View {

    @State private var isBlinking = false

    var body: some View {
        VStack(spacing: 8) {

            Spacer()

            pixelPet

            Text("Pixel")
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(.white.opacity(0.42))

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white.opacity(0.035))
        .clipShape(cardShape)
        .overlay {
            cardShape
                .stroke(
                    Color.white.opacity(0.07),
                    lineWidth: 0.7
                )
        }
        .onAppear {
            startBlinking()
        }
    }

    // MARK: - Pet

    private var pixelPet: some View {
        VStack(spacing: 3) {

            HStack(spacing: 4) {
                pixelBlock
                pixelBlock
            }

            HStack(spacing: 5) {
                eye
                eye
            }

            HStack(spacing: 2) {
                pixelBlock
                pixelBlock
                pixelBlock
            }
        }
        .padding(10)
        .background {
            RoundedRectangle(
                cornerRadius: 8,
                style: .continuous
            )
            .fill(Color.white.opacity(0.07))
        }
    }

    private var eye: some View {
        Rectangle()
            .fill(Color.white.opacity(0.8))
            .frame(
                width: 5,
                height: isBlinking ? 1 : 5
            )
    }

    private var pixelBlock: some View {
        Rectangle()
            .fill(Color.white.opacity(0.55))
            .frame(width: 6, height: 6)
    }

    private var cardShape: RoundedRectangle {
        RoundedRectangle(
            cornerRadius: 21,
            style: .continuous
        )
    }

    private func startBlinking() {
        Timer.scheduledTimer(
            withTimeInterval: 3,
            repeats: true
        ) { _ in
            withAnimation(.easeInOut(duration: 0.12)) {
                isBlinking = true
            }

            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.18
            ) {
                withAnimation(.easeInOut(duration: 0.12)) {
                    isBlinking = false
                }
            }
        }
    }
}
