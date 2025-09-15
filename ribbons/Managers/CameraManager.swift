//
//  CameraManager.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 15/09/25.
//


import AVFoundation

class CameraManager: NSObject, ObservableObject, AVCapturePhotoCaptureDelegate, AVCaptureFileOutputRecordingDelegate {
    let session = AVCaptureSession()
    private var currentInput: AVCaptureDeviceInput?
    private let photoOutput = AVCapturePhotoOutput()
    private let movieOutput = AVCaptureMovieFileOutput()
    
    @Published var capturedImage: UIImage?
    @Published var recordedVideoURL: URL?
    @Published var isFlashOn: Bool = false
    
    override init() {
        super.init()
        session.sessionPreset = .high
        setupCamera(position: .back)
    }
    
    private func setupCamera(position: AVCaptureDevice.Position) {
        session.beginConfiguration()
        
        if let currentInput = currentInput {
            session.removeInput(currentInput)
        }
        
        if let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: position),
           let input = try? AVCaptureDeviceInput(device: device),
           session.canAddInput(input) {
            session.addInput(input)
            currentInput = input
        }
        
        if !session.outputs.contains(photoOutput), session.canAddOutput(photoOutput) {
            session.addOutput(photoOutput)
        }
        
        if !session.outputs.contains(movieOutput), session.canAddOutput(movieOutput) {
            session.addOutput(movieOutput)
        }
        
        session.commitConfiguration()
    }
    
    func switchCamera() {
        guard let currentInput = currentInput else { return }
        let newPosition: AVCaptureDevice.Position = (currentInput.device.position == .back) ? .front : .back
        setupCamera(position: newPosition)
    }
    
    func start() {
        DispatchQueue.global(qos: .background).async {
            if !self.session.isRunning {
                self.session.startRunning()
            }
        }
    }
    
    func stop() {
        if session.isRunning {
            session.stopRunning()
        }
    }
    
    // Foto
    func takePhoto() {
            let settings = AVCapturePhotoSettings()
            if let device = currentInput?.device, device.hasFlash {
                settings.flashMode = isFlashOn ? .on : .off
            }
            photoOutput.capturePhoto(with: settings, delegate: self)
        }
    
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        guard let data = photo.fileDataRepresentation(),
              let image = UIImage(data: data) else { return }
        DispatchQueue.main.async {
            self.capturedImage = image
        }
    }
    
    // Vídeo
    func startRecording() {
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".mov")
        movieOutput.startRecording(to: tempURL, recordingDelegate: self)
    }
    
    func stopRecording() {
        if movieOutput.isRecording {
            movieOutput.stopRecording()
        }
    }
    
    // Delegate do vídeo
    func fileOutput(_ output: AVCaptureFileOutput, didFinishRecordingTo outputFileURL: URL, from connections: [AVCaptureConnection], error: Error?) {
        DispatchQueue.main.async {
            if error == nil {
                self.recordedVideoURL = outputFileURL
            }
        }
    }
    
    func toggleTorch(on: Bool) {
            guard let device = currentInput?.device,
                  device.hasTorch else { return }
            do {
                try device.lockForConfiguration()
                device.torchMode = on ? .on : .off
                device.unlockForConfiguration()
            } catch {
                print("Erro ao controlar torch: \(error)")
            }
        }
}
