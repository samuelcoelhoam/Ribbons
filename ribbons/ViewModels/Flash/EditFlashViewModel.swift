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
    
    private let log = Logger(subsystem: "ribbons", category: "EditFlashViewModel")
    
    func saveFlash(image: UIImage, completion: @escaping (Bool) -> Void) {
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
                    //  Criar o registro Flash
//                    let flashRecord = CKRecord(recordType: "Flash")
//                    flashRecord["user"] = CKRecord.Reference(recordID: user.recordID, action: .none)
//                    flashRecord["photo"] = photoRef
//                    flashRecord["date"] = Date()
//                    
//                    CloudKitService.shared.save(record: flashRecord) { result in
//                        DispatchQueue.main.async {
//                            self.isSaving = false
//                            switch result {
//                            case .success:
//                                self.success = true
//                                completion(true)
//                            case .failure(let error):
//                                self.errorMessage = "Erro ao salvar Flash: \(error.localizedDescription)"
//                                self.log.error("saveFlash() -> erro: \(error.localizedDescription)")
//                                completion(false)
//                            }
//                        }
//                    }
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
        
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            completion(.failure(NSError(domain: "SavePhoto", code: -2, userInfo: [
                NSLocalizedDescriptionKey: "Erro ao converter imagem"
            ])))
            return
        }
        
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("flash_\(UUID().uuidString).jpg")
        
        do {
            try imageData.write(to: tempURL)
        } catch {
            completion(.failure(error))
            return
        }
        
        let asset = CKAsset(fileURL: tempURL)
        let record = CKRecord(recordType: "Photo")
        record["file"] = asset
        
        CloudKitService.shared.save(record: record) { result in
            // limpar arquivo temporário após o upload
            try? FileManager.default.removeItem(at: tempURL)
            
            switch result {
            case .success(let savedRecord):
                let reference = CKRecord.Reference(recordID: savedRecord.recordID, action: .none)
                completion(.success(reference))
                
            case .failure(let error as CKError):
                // se for erro de rede ou temporário, tenta novamente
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
