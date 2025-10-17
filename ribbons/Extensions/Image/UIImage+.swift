//
//  UIImage+.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 16/10/25.
//


public extension UIImage {
    func mergeWith(drawing: PKDrawing, size: CGSize) -> UIImage {
        let drawingImage = drawing.image(from: CGRect(origin: .zero, size: size), scale: 1.0)
        UIGraphicsBeginImageContextWithOptions(size, false, 0)
        self.draw(in: CGRect(origin: .zero, size: size))
        drawingImage.draw(in: CGRect(origin: .zero, size: size))
        let mergedImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return mergedImage ?? self
    }
}
