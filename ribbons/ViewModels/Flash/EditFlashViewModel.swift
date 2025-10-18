//
//  EditFlashViewModel.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 17/10/25.
//


import Foundation
import CloudKit
import UIKit
import os

@MainActor
final class EditFlashViewModel: ObservableObject {
    @Published var isSaving = false
    @Published var errorMessage: String?
    @Published var success = false
    @Published var uploadProgress: Double = 0.0

    private let log = Logger(subsystem: "ribbons", category: "EditFlashViewModel")
    
    func saveFlash(image: UIImage, feedViewModel: FlashFeedViewModel, completion: @escaping (Bool) -> Void) {
        isSaving = true
        errorMessage = nil
        
        UserRepository.shared.ensureUser { user in
            guard let user = user else {
                self.errorMessage = "Usuário não encontrado"
                self.isSaving = false
                completion(false)
                return
            }
            
            self.savePhoto(image: image, retryCount: 0) { result in
                switch result {
                case .success(let photoRef):
//                      Criar o registro Flash
                    
                    let flashRecord = CKRecord(recordType: "Flash")
                    flashRecord["user"] = CKRecord.Reference(recordID: user.recordID, action: .none)
                    flashRecord["photo"] = photoRef
                    flashRecord["date"] = Date()
                    
                    CloudKitService.shared.save(record: flashRecord) { result in
                        DispatchQueue.main.async {
                            self.isSaving = false
                            switch result {
                            case .success(let savedRecord):
                                self.success = true
                                let newFlash = Flash(record: savedRecord)
                                feedViewModel.insertFlash(newFlash)

                                completion(true)
                            case .failure(let error):
                                self.errorMessage = "Erro ao salvar Flash: \(error.localizedDescription)"
                                self.log.error("saveFlash() -> erro: \(error.localizedDescription)")
                                completion(false)
                            }
                        }
                    }
                    
                    self.isSaving = false
                    completion(true)

                case .failure(let error):
                    DispatchQueue.main.async {
                        self.errorMessage = "Erro ao salvar imagem: \(error.localizedDescription)"
                        self.isSaving = false
                        completion(false)
                    }
                }
            }
        }
    }
    
    
    // MARK: - Salvar imagem (com retry)
    private func savePhoto(image: UIImage, retryCount: Int, completion: @escaping (Result<CKRecord.Reference, Error>) -> Void) {
        guard retryCount < 3 else {
            completion(.failure(NSError(domain: "SavePhoto", code: -1, userInfo: [
                NSLocalizedDescriptionKey: "Número máximo de tentativas atingido"
            ])))
            return
        }
        
        uploadProgress = 0.1 // Início

        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            completion(.failure(NSError(domain: "SavePhoto", code: -2, userInfo: [
                NSLocalizedDescriptionKey: "Erro ao converter imagem"
            ])))
            return
        }

        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("flash_\(UUID().uuidString).jpg")
        
        do {
            try imageData.write(to: tempURL)
            uploadProgress = 0.3 // Arquivo pronto localmente
        } catch {
            completion(.failure(error))
            return
        }

        let asset = CKAsset(fileURL: tempURL)
        let record = CKRecord(recordType: "Photo")
        record["file"] = asset

        // Simular progresso durante o upload
        DispatchQueue.global().async {
            for i in 1...5 {
                Thread.sleep(forTimeInterval: 0.2)
                Task { @MainActor in
                    self.uploadProgress = 0.3 + Double(i) * 0.1
                }
            }
        }

        CloudKitService.shared.save(record: record) { result in
            try? FileManager.default.removeItem(at: tempURL)

            switch result {
            case .success(let savedRecord):
                Task { @MainActor in
                    self.uploadProgress = 0.9 // Quase finalizando
                }

                let reference = CKRecord.Reference(recordID: savedRecord.recordID, action: .none)
                completion(.success(reference))

            case .failure(let error as CKError):
                if error.code == .networkUnavailable || error.code == .serviceUnavailable {
                    DispatchQueue.global().asyncAfter(deadline: .now() + 2) {
                        self.savePhoto(image: image, retryCount: retryCount + 1, completion: completion)
                    }
                } else {
                    completion(.failure(error))
                }

            case .failure(let error):
                completion(.failure(error))
            }
        }
    }

}
