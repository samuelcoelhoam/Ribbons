//
//  PermissionsManager.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 13/09/25.
//

import Foundation
import CloudKit
import os
import GoogleSignIn

class PermissionsManager: ObservableObject {
    var database = CloudKitService.shared
    var userRepository = UserRepository.shared
    var logger = Logger(subsystem: "com.ribbons.permissions", category: "PermissionsManager")
    
    func deleteLocalCredentials(service: Service) {
        logger.info("Iniciando deleteLocalCredentials para serviço: \(service.rawValue)")
        
        if service == .youtube {
            logger.info("Serviço é YouTube, tentando ler token do Keychain")
            if let tokenData = KeychainHelper.shared.read(service: "YouTube", account: "accessToken"),
               let accessToken = String(data: tokenData, encoding: .utf8) {
                logger.info("Token encontrado no Keychain, iniciando revogação")
                
                GIDSignIn.sharedInstance.signOut()
                logger.info("Deslogou do Google")
                
                revokeGoogleToken(accessToken) { result in
                    switch result {
                    case .success:
                        self.logger.info("Token do YouTube revogado com sucesso, removendo do Keychain")
                        KeychainHelper.shared.delete(service: "YouTube", account: "accessToken")
                        self.logger.info("Token deletado do Keychain")
                    case .failure(let error):
                        self.logger.error("Erro ao revogar token do YouTube: \(error.localizedDescription)")
                    }
                }
            } else {
                logger.warning("Nenhum token encontrado no Keychain para YouTube")
            }
        } else {
            logger.info("Serviço não é YouTube (\(service.rawValue)), tentando deletar chave local")
            KeychainHelper.shared.delete(service: service.rawValue, account: service.keyChain)
            logger.info("Chaves locais do serviço \(service.rawValue) removidas")
        }
    }
    
    func deleteService(service: Service) {
        logger.info("Iniciando deleteService para serviço: \(service.rawValue)")
        
        guard let user = userRepository.currentUser else {
            logger.error("Nenhum usuário logado em userRepository")
            return
        }
        logger.info("👤 Usuário encontrado: \(user.recordID.recordName, privacy: .public)")
        
        deleteLocalCredentials(service: service)
        
        // deletar Interests relacionados no CloudKit
        logger.info("📡 Buscando Interests no CloudKit para serviço \(service.rawValue)")
        let predicateInterest = NSPredicate(
            format: "service == %@ AND user == %@",
            service.rawValue,
            CKRecord.Reference(recordID: user.recordID, action: .none)
        )
        
        database.deleteAll(recordType: "Interest", predicate: predicateInterest) { result in
            switch result {
            case .success(let deletedRecords):
                self.logger.info("\(deletedRecords.count) Interests apagados para o serviço \(service.rawValue)")
                
                // Apagar Matches relacionados
                for interest in deletedRecords {
                    self.logger.info("📡 Apagando matches relacionados ao Interest \(interest.recordID.recordName)")
                    MatchService.shared.deleteMatch(withInterest: interest) { result in
                        switch result {
                        case .success(let matchesApagados):
                            self.logger.info("\(matchesApagados.count) matches apagados para Interest \(interest.recordID.recordName)")
                        case .failure(let error):
                            self.logger.error("Erro ao apagar matches para Interest \(interest.recordID.recordName): \(error.localizedDescription)")
                        }
                    }
                }
                
                if !service.key.isEmpty {
                    self.logger.info("Limpando chave \(service.key) no registro do usuário")
                    self.database.update(recordID: user.recordID) { record in
                        record[service.key] = nil // melhor usar nil ao invés de ""
                    } completion: { result in
                        switch result {
                        case .success:
                            self.logger.info("Chave \(service.key) limpa no CloudKit")
                        case .failure(let error):
                            self.logger.error("Erro ao limpar chave \(service.key): \(error.localizedDescription)")
                        }
                    }
                } else {
                    self.logger.warning("service.key está vazio, ignorando limpeza de chave")
                }

                
            case .failure(let error):
                self.logger.error("Erro ao deletar Interests: \(error.localizedDescription)")
            }
        }
        
        // atualizar status da permissão localmente
        logger.info("Atualizando status da permissão local para .denied (key: \(service.permissionKey))")
        updatePermissionStatus(.denied, key: service.permissionKey)
    }

    func revokeGoogleToken(_ token: String, completion: @escaping (Result<Void, Error>) -> Void) {
        logger.info("Iniciando revogação do token Google")
        
        guard let url = URL(string: "https://oauth2.googleapis.com/revoke?token=\(token)") else {
            logger.error("URL de revogação inválida")
            completion(.failure(NSError(domain: "URL inválida", code: 0)))
            return
        }
        
        logger.info("Requisição POST para: \(url.absoluteString, privacy: .public)")
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        let task = URLSession.shared.dataTask(with: request) { _, response, error in
            if let error = error {
                self.logger.error("Erro de rede ao revogar token: \(error.localizedDescription)")
                completion(.failure(error))
                return
            }
            
            if let httpResponse = response as? HTTPURLResponse {
                self.logger.info("Resposta HTTP recebida: \(httpResponse.statusCode)")
                if httpResponse.statusCode == 200 {
                    completion(.success(()))
                } else {
                    completion(.failure(NSError(domain: "Revogação falhou", code: httpResponse.statusCode)))
                }
            } else {
                self.logger.error("Resposta inesperada (não é HTTPURLResponse)")
                completion(.failure(NSError(domain: "Resposta inválida", code: -1)))
            }
        }
        
        task.resume()
    }
    
    func updatePermissionStatus(_ status: PermissionStatus, key: String) {
        logger.info("Gravando status de permissão (\(status.rawValue)) em UserDefaults para key: \(key)")
        UserDefaults.standard.setPermissionStatus(status, forKey: key)
        logger.info("Status atualizado em UserDefaults")
    }
}
