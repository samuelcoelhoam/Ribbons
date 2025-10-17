//
//  PencilCanvasView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 16/10/25.
//

import SwiftUI
import PencilKit

struct PencilCanvasView: UIViewRepresentable {
    @Binding var canvasView: PKCanvasView
    @State var tool = PKToolPicker()
    var isDrawing: Bool
    let onSaved: () -> Void
    
    func makeUIView(context: Context) -> PKCanvasView {
        canvasView.backgroundColor = .clear
        canvasView.isOpaque = false
        
        canvasView.tool = PKInkingTool(.pen, color: .red, width: 50)
        canvasView.delegate = context.coordinator
        canvasView.drawingPolicy = .anyInput
        showTools()
        return canvasView
    }
    
    func updateUIView(_ uiView: PKCanvasView, context: Context) {
        if isDrawing {
            showTools()
        } else {
            hideTools()
        }
    }
    
    func dismantleUIView(_ uiView: PKCanvasView, coordinator: Coordinator) {
        tool.setVisible(false, forFirstResponder: uiView)
        tool.removeObserver(uiView)
        
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(canvasView: $canvasView, onSaved: onSaved)
    }
}

class Coordinator: NSObject {
    
    var canvasView: Binding<PKCanvasView>
    let onSaved: () -> Void
    
    init(canvasView: Binding<PKCanvasView>, onSaved: @escaping () -> Void) {
        self.canvasView = canvasView
        self.onSaved = onSaved
    }
}

extension Coordinator : PKCanvasViewDelegate {
    func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
//        if !canvasView.drawing.bounds.isEmpty {
//            onSaved()
//        }
    }
}

private extension PencilCanvasView {
    func showTools() {
        tool.setVisible(true, forFirstResponder: canvasView)
        tool.addObserver(canvasView)
        canvasView.becomeFirstResponder()
    }
    func hideTools() {
        tool.setVisible(false, forFirstResponder: canvasView)
        tool.removeObserver(canvasView)
        canvasView.resignFirstResponder()
    }
}
