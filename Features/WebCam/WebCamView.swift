import SwiftUI

struct WebcamView: View {

    @StateObject
    private var webcam = WebcamManager.shared
    @State
    private var flashOpacity = 0.0
    @State
    private var hoveringCapture = false

    var body: some View {

        ZStack {

            if webcam.permissionDenied {

                permissionView

            } else {

                CameraPreview(session: webcam.session)
                Color.white
                    .opacity(flashOpacity)
                    .allowsHitTesting(false)
                
                if webcam.photoSaved {

                    VStack {

                        HStack {

                            Image(systemName: "checkmark.circle.fill")

                            Text("Saved to Desktop")
                                .font(.system(size: 13, weight: .medium))
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(.ultraThinMaterial)
                        .clipShape(Capsule())

                        Spacer()
                    }
                    .padding(.top, 16)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .animation(.spring(response: 0.35, dampingFraction: 0.85),
                               value: webcam.photoSaved)
                }

                VStack {

                    Spacer()

                    HStack {

                        Spacer()

                        captureButton
                    }
                }
                .padding(18)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .clipShape(
            RoundedRectangle(
                cornerRadius: 20,
                style: .continuous
            )
        )
        .overlay {

            RoundedRectangle(cornerRadius: 20)
                .stroke(
                    Color.white.opacity(0.08),
                    lineWidth: 1
                )
        }
        .onAppear {

            webcam.start()
        }
        .onDisappear {

            webcam.stop()
        }
    }

    private var permissionView: some View {

        VStack(spacing: 12) {

            Image(systemName: "video.slash.fill")
                .font(.system(size: 40))

            Text("Camera Access Required")
                .font(.headline)

            Text("Enable camera permission in System Settings.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    private var captureButton: some View {

        Button {

            withAnimation(.easeOut(duration: 0.05)) {
                flashOpacity = 1
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {

                withAnimation(.easeOut(duration: 0.15)) {
                    flashOpacity = 0
                }
            }

            webcam.capturePhoto()

        } label: {

            Image(systemName: "camera.fill")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 46, height: 46)
                .background(
                    Circle()
                        .fill(.black.opacity(0.45))
                )
                .overlay {
                    Circle()
                        .stroke(
                            Color.white.opacity(0.15),
                            lineWidth: 1
                        )
                }
                .scaleEffect(hoveringCapture ? 1.08 : 1.0)
        }
        .buttonStyle(.plain)
        .onHover { hovering in

            withAnimation(
                .spring(
                    response: 0.25,
                    dampingFraction: 0.65
                )
            ) {
                hoveringCapture = hovering
            }
        }
    }
}
