import SwiftUI
import AVFoundation
import AppKit

struct CameraPreview: NSViewRepresentable {

    let session: AVCaptureSession

    func makeNSView(context: Context) -> PreviewView {

        let view = PreviewView()

        view.previewLayer.session = session
        view.previewLayer.videoGravity = .resizeAspect

        return view
    }

    func updateNSView(
        _ nsView: PreviewView,
        context: Context
    ) {

        nsView.previewLayer.session = session
    }
}

final class PreviewView: NSView {

    override init(frame frameRect: NSRect) {

        super.init(frame: frameRect)

        wantsLayer = true
    }

    required init?(coder: NSCoder) {

        fatalError("init(coder:) has not been implemented")
    }

    override func layout() {

        super.layout()

        previewLayer.frame = bounds
    }

    var previewLayer: AVCaptureVideoPreviewLayer {

        if let layer = layer as? AVCaptureVideoPreviewLayer {

            return layer
        }

        let preview = AVCaptureVideoPreviewLayer()

        self.layer = preview

        return preview
    }

    override func makeBackingLayer() -> CALayer {

        AVCaptureVideoPreviewLayer()
    }
}
