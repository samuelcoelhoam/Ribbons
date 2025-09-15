//
//  CameraBackgroundView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 15/09/25.
//

import SwiftUI

struct CameraBackgroundView: UIViewControllerRepresentable {
    @ObservedObject var cameraManager: CameraManager
    
    func makeUIViewController(context: Context) -> UIViewController {
        let controller = UIViewController()
        let cameraView = CameraPreviewView(frame: UIScreen.main.bounds)
        controller.view = cameraView
        
        (controller.view as? CameraPreviewView)?.configure(session: cameraManager.session)
        cameraManager.start()
        
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
}
