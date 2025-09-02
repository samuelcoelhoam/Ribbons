//
//  FriendshipRequestService+DeeplinkOperations.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 02/09/25.
//

import Foundation
import CloudKit

extension FriendRequestService {
    //MARK: FRIEND REQUEST FROM DEEPLINK RELATED OPERATIONS
    
    //acha pedidos com o invite token do link
    func handleOpenFriendshipRequest(inviteToken: String, completion: @escaping (Bool) -> Void) {
        
        userRepository.ensureUser { user in
            guard let user else {
                self.friendRequests = []
                return
            }
            
            let predicate = NSPredicate(format: "inviteToken == %@", inviteToken)
            
            CloudKitService.shared.fetch(
                recordType: "FriendRequests",
                predicate: predicate
            ) { [weak self] result in
                switch result {
                case .success(let records):
                    guard let requestRecord = records.first else {
                        self?.log.warning("Nenhum pedido encontrado para o token \(inviteToken)")
                        completion(false)
                        return
                    }
                    
                    CloudKitService.shared.update(
                        recordID: requestRecord.recordID,
                        modify: { record in
                            record["toUser"] = CKRecord.Reference(recordID: user.recordID,
                                                                  action: .deleteSelf)
                        },
                        completion: { result in
                            switch result {
                            case .success(let updatedRecord):
                                self?.log.info("success: usuário atualizado")
                                self?.currentInvite = FriendRequest(record: updatedRecord)
                                self?.userRepository.fetchUserInfo(userRef: updatedRecord["fromUser"] as! CKRecord.Reference) { user in
                                    guard let user else { return }
                                    DispatchQueue.main.async {
                                        self?.currentSender = user
                                    }
                                }
                                completion(true)
                                
                            case .failure(let error):
                                self?.log.error("error: handleOpenFriendshipRequest() -> \(error.localizedDescription)")
                                completion(false)
                            }
                        }
                    )
                    
                case .failure(let error):
                    self?.log.error("Erro ao buscar convites: \(error.localizedDescription)")
                    completion(false)
                }
            }
        }
    }

    //lidar com o deep link
    //TODO: UTILIZAR ESSES RESULTS PARA ALGO
    func handleDeeplink(url: URL) {
        
        print("Recebi Universal Link:", url.absoluteString)
        
        if url.pathComponents.contains("invite"),
           let token = url.pathComponents.last {
            handleOpenFriendshipRequest(inviteToken: token) { result in
                if result {
                    self.log.info("info: handleDeeplink() -> result")
                } else {
                    self.log.error("error: handleDeeplink() -> erro ao criar openFriendshipRequest")
                }
            }
        }
    }
}
