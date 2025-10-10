//
//  CameraManager.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 15/09/25.
//


import AVFoundation
import UIKit

class CameraManager: NSObject, ObservableObject, AVCapturePhotoCaptureDelegate, AVCaptureFileOutputRecordingDelegate {
    let session = AVCaptureSession()
    private var videoInput: AVCaptureDeviceInput?
    private var audioInput: AVCaptureDeviceInput?
    private let photoOutput = AVCapturePhotoOutput()
    private let movieOutput = AVCaptureMovieFileOutput()
    
    @Published var capturedImage: UIImage?
    @Published var recordedVideoURL: URL?
    @Published var isFlashOn: Bool = false
    
    override init() {
        super.init()
        session.sessionPreset = .high
        setupCamera(position: .back)
        setupAudio() // ADICIONAR CONFIGURAÇÃO DE ÁUDIO
    }
    
    private func setupCamera(position: AVCaptureDevice.Position) {
        session.beginConfiguration()
        
        // Remover apenas a entrada de vídeo, manter áudio
        if let videoInput = videoInput {
            session.removeInput(videoInput)
        }
        
        // Configurar dispositivo de vídeo
        if let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: position),
           let input = try? AVCaptureDeviceInput(device: device),
           session.canAddInput(input) {
            session.addInput(input)
            videoInput = input
        }
        
        // Garantir que a saída de foto está configurada
        if !session.outputs.contains(photoOutput), session.canAddOutput(photoOutput) {
            session.addOutput(photoOutput)
        }
        
        // Garantir que a saída de vídeo está configurada
        if !session.outputs.contains(movieOutput), session.canAddOutput(movieOutput) {
            session.addOutput(movieOutput)
        }
        
        session.commitConfiguration()
    }
    
    // NOVO MÉTODO: Configurar áudio
    private func setupAudio() {
        session.beginConfiguration()
        
        // Remover áudio anterior se existir
        if let audioInput = audioInput {
            session.removeInput(audioInput)
        }
        
        // Configurar dispositivo de áudio
        if let audioDevice = AVCaptureDevice.default(for: .audio),
           let audioInput = try? AVCaptureDeviceInput(device: audioDevice),
           session.canAddInput(audioInput) {
            session.addInput(audioInput)
            self.audioInput = audioInput
        }
        
        session.commitConfiguration()
    }
    
    func switchCamera() {
        guard let currentInput = videoInput else { return }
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
        if let device = videoInput?.device, device.hasFlash {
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
                // Verificar se o vídeo tem áudio
                self.checkAudioPresence(in: outputFileURL)
                self.recordedVideoURL = outputFileURL
            } else {
                print("Erro na gravação: \(error!.localizedDescription)")
            }
        }
    }
    
    // NOVO MÉTODO: Verificar se o vídeo tem áudio
    private func checkAudioPresence(in videoURL: URL) {
        let asset = AVURLAsset(url: videoURL)
        let audioTracks = asset.tracks(withMediaType: .audio)
        
        if audioTracks.isEmpty {
            print("⚠️ AVISO: Vídeo gravado sem áudio!")
        } else {
            print("✅ Vídeo gravado com \(audioTracks.count) trilha(s) de áudio")
        }
    }
    
    func toggleTorch(on: Bool) {
        guard let device = videoInput?.device,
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
//class CameraManager: NSObject, ObservableObject, AVCapturePhotoCaptureDelegate, AVCaptureFileOutputRecordingDelegate {
//    let session = AVCaptureSession()
//    private var currentInput: AVCaptureDeviceInput?
//    private let photoOutput = AVCapturePhotoOutput()
//    private let movieOutput = AVCaptureMovieFileOutput()
//    
//    @Published var capturedImage: UIImage?
//    @Published var recordedVideoURL: URL?
//    @Published var isFlashOn: Bool = false
//    
//    override init() {
//        super.init()
//        session.sessionPreset = .high
//        setupCamera(position: .back)
//    }
//    
//    private func setupCamera(position: AVCaptureDevice.Position) {
//        session.beginConfiguration()
//        
//        if let currentInput = currentInput {
//            session.removeInput(currentInput)
//        }
//        
//        if let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: position),
//           let input = try? AVCaptureDeviceInput(device: device),
//           session.canAddInput(input) {
//            session.addInput(input)
//            currentInput = input
//        }
//        
//        if !session.outputs.contains(photoOutput), session.canAddOutput(photoOutput) {
//            session.addOutput(photoOutput)
//        }
//        
//        if !session.outputs.contains(movieOutput), session.canAddOutput(movieOutput) {
//            session.addOutput(movieOutput)
//        }
//        
//        session.commitConfiguration()
//    }
//    
//    func switchCamera() {
//        guard let currentInput = currentInput else { return }
//        let newPosition: AVCaptureDevice.Position = (currentInput.device.position == .back) ? .front : .back
//        setupCamera(position: newPosition)
//    }
//    
//    func start() {
//        DispatchQueue.global(qos: .background).async {
//            if !self.session.isRunning {
//                self.session.startRunning()
//            }
//        }
//    }
//    
//    func stop() {
//        if session.isRunning {
//            session.stopRunning()
//        }
//    }
//    
//    // Foto
//    func takePhoto() {
//            let settings = AVCapturePhotoSettings()
//            if let device = currentInput?.device, device.hasFlash {
//                settings.flashMode = isFlashOn ? .on : .off
//            }
//            photoOutput.capturePhoto(with: settings, delegate: self)
//        }
//    
//    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
//        guard let data = photo.fileDataRepresentation(),
//              let image = UIImage(data: data) else { return }
//        DispatchQueue.main.async {
//            self.capturedImage = image
//        }
//    }
//    
//    // Vídeo
//    func startRecording() {
//        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".mov")
//        movieOutput.startRecording(to: tempURL, recordingDelegate: self)
//    }
//    
//    func stopRecording() {
//        if movieOutput.isRecording {
//            movieOutput.stopRecording()
//        }
//    }
//    
//    // Delegate do vídeo
//    func fileOutput(_ output: AVCaptureFileOutput, didFinishRecordingTo outputFileURL: URL, from connections: [AVCaptureConnection], error: Error?) {
//        DispatchQueue.main.async {
//            if error == nil {
//                self.recordedVideoURL = outputFileURL
//            }
//        }
//    }
//    
//    func toggleTorch(on: Bool) {
//            guard let device = currentInput?.device,
//                  device.hasTorch else { return }
//            do {
//                try device.lockForConfiguration()
//                device.torchMode = on ? .on : .off
//                device.unlockForConfiguration()
//            } catch {
//                print("Erro ao controlar torch: \(error)")
//            }
//        }
//}

