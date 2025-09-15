//
//  CameraPreviewView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 15/09/25.
//

import SwiftUI
import AVFoundation

class CameraPreviewView: UIView {
    private var previewLayer: AVCaptureVideoPreviewLayer?
    
    func configure(session: AVCaptureSession) {
        previewLayer = AVCaptureVideoPreviewLayer(session: session)
        previewLayer?.videoGravity = .resizeAspectFill
        previewLayer?.frame = bounds
        if let previewLayer = previewLayer {
            layer.addSublayer(previewLayer)
        }
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        previewLayer?.frame = bounds
    }
}
