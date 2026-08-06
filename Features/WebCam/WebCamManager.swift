import AVFoundation
import SwiftUI
import Combine

@MainActor
final class WebcamManager: NSObject, ObservableObject, AVCapturePhotoCaptureDelegate {

    static let shared = WebcamManager()

    @Published
    var permissionDenied = false
    @Published
    var photoSaved = false

    let session = AVCaptureSession()
    let photoOutput = AVCapturePhotoOutput()

    private var configured = false

    func start() {
        
        print("Webcam start called")
        let status = AVCaptureDevice.authorizationStatus(for: .video)

        print("Status:", status.rawValue)
        
        switch AVCaptureDevice.authorizationStatus(for: .video) {

        case .authorized:
            configureIfNeeded()
            session.startRunning()

        case .notDetermined:
            
            print("Requesting camera permission...")

            AVCaptureDevice.requestAccess(for: .video) { granted in
                
                print("Permission callback:", granted)

                DispatchQueue.main.async {

                    if granted {

                        self.configureIfNeeded()
                        self.session.startRunning()

                    } else {

                        self.permissionDenied = true
                    }
                }
            }

        default:

            print("Camera authorization status:",
                  AVCaptureDevice.authorizationStatus(for: .video))

            permissionDenied = true
        }
    }

    func stop() {

        guard session.isRunning else {
            return
        }

        session.stopRunning()
    }

    private func configureIfNeeded() {

        guard !configured else {
            return
        }

        session.beginConfiguration()

        guard
            let device = AVCaptureDevice.default(
                .builtInWideAngleCamera,
                for: .video,
                position: .front
            ),
            let input = try? AVCaptureDeviceInput(device: device),
            session.canAddInput(input)
        else {
            session.commitConfiguration()
            return
        }

        session.addInput(input)
        if session.canAddOutput(photoOutput) {

            session.addOutput(photoOutput)
        }

        session.commitConfiguration()

        configured = true
    }
    func capturePhoto() {

        let settings = AVCapturePhotoSettings()

        settings.flashMode = .off

        photoOutput.capturePhoto(
            with: settings,
            delegate: self
        )
    }
    func photoOutput(
        _ output: AVCapturePhotoOutput,
        didFinishProcessingPhoto photo: AVCapturePhoto,
        error: Error?
    ) {

        guard
            error == nil,
            let data = photo.fileDataRepresentation()
        else {
            print("Failed to capture photo")
            return
        }

        savePhoto(data)
    }
    private func savePhoto(_ data: Data) {

        let fileManager = FileManager.default

        let desktop = fileManager.urls(
            for: .desktopDirectory,
            in: .userDomainMask
        ).first!

        let folder = desktop
            .appendingPathComponent("SmartIsland Captures")

        try? fileManager.createDirectory(
            at: folder,
            withIntermediateDirectories: true
        )

        let formatter = DateFormatter()

        formatter.dateFormat = "yyyyMMdd_HHmmss"

        let name = "IMG_\(formatter.string(from: Date())).jpg"

        let url = folder.appendingPathComponent(name)

        do {

            try data.write(to: url)
            photoSaved = true

            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {

                self.photoSaved = false
            }

            print("Saved:", url.path)

        } catch {

            print(error)
        }
    }
}
