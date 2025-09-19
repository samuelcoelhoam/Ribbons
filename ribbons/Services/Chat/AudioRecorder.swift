//
//  AudioRecorder.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 19/09/25.
//

import AVFoundation

class AudioRecorder: NSObject, ObservableObject {
    private var recorder: AVAudioRecorder?
    @Published var isRecording = false
    private var outputURL: URL?
    
    // MARK: - Permissão
    private func requestPermission(completion: @escaping (Bool) -> Void) {
        AVAudioSession.sharedInstance().requestRecordPermission { allowed in
            DispatchQueue.main.async {
                completion(allowed)
            }
        }
    }
    
    // MARK: - Início da gravação
    func startRecording() {
        requestPermission { [weak self] allowed in
            guard let self = self else { return }
            
            if !allowed {
                print("⚠️ Permissão de microfone negada")
                return
            }
            
            let settings: [String: Any] = [
                AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
                AVSampleRateKey: 44100,                  // mais confiável para voz
                AVNumberOfChannelsKey: 1,                // mono
                AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
            ]
            
            let filename = "audio_\(UUID().uuidString).m4a"
            let url = FileManager.default.temporaryDirectory.appendingPathComponent(filename)
            self.outputURL = url
            
            do {
                let session = AVAudioSession.sharedInstance()
                try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
                try session.setActive(true)
                
                self.recorder = try AVAudioRecorder(url: url, settings: settings)
                self.recorder?.prepareToRecord()   // garante inicialização
                self.recorder?.record()
                self.isRecording = true
                print("🎙️ Gravação iniciada em \(url.lastPathComponent)")
            } catch {
                print("❌ Erro ao iniciar gravação: \(error)")
            }
        }
    }
    
    // MARK: - Encerrar gravação
    func stopRecording() -> URL? {
        recorder?.stop()
        isRecording = false
        print("⏹️ Gravação encerrada. Arquivo em: \(outputURL?.lastPathComponent ?? "nil")")
        return outputURL
    }
}
