//
//  View+Snapshot.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 16/10/25.
//

import Foundation
import SwiftUI

extension View {
    func snapshot() -> UIImage? {
        let renderer = ImageRenderer(content: self)
        renderer.scale = UIScreen.main.scale
        return renderer.uiImage
    }
}


struct ShareSheet: UIViewControllerRepresentable {
    var items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

extension View {
    func snapshotFromScreen() -> UIImage? {
        let windowScene = UIApplication.shared.connectedScenes
            .first as? UIWindowScene
        let window = windowScene?.windows.first

        let hosting = UIHostingController(rootView: self)
        hosting.view.frame = UIScreen.main.bounds
        window?.rootViewController?.view.addSubview(hosting.view)

        let image = hosting.view.asImage()
        hosting.view.removeFromSuperview()
        return image
    }
}

extension UIView {
    func asImage() -> UIImage {
        let renderer = UIGraphicsImageRenderer(bounds: bounds)
        return renderer.image { context in
            layer.render(in: context.cgContext)
        }
    }
}
