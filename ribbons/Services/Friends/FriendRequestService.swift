//
//  FriendRequestService.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 30/08/25.
//

import Foundation
import CloudKit
import os

class FriendRequestService: ObservableObject{
    @Published var currentUser: CKRecord? = nil
    @Published var currentInvite: FriendRequest? = nil
    @Published var currentSender: User? = nil
    @Published var friendRequests: [FriendRequest] = []
    @Published var requests: [FriendRequest : User] = [:]
    
    static let shared = FriendRequestService()
    
    private let log = Logger()
    
    init() {
        Task {
            returnUser { _ in }
        }
    }
    
    //MARK: USER RELATED OPERATIONS
    
    //voltar o usuário dele no CloudKit para eventuais pedidos de amizade que vão ser criados
    
    func returnUser(completion: @escaping (CKRecord?) -> Void) {
        if let userIdData = KeychainHelper.shared.read(service: "appleSignIn", account: "userId"),
           let userId = String(data: userIdData, encoding: .utf8) {
            
            let predicate = NSPredicate(format: "userId == %@", userId)
            CloudKitService.shared.fetch(
                recordType: "User",
                predicate: predicate
            ) { [weak self] result in
                switch result {
                case .success(let records):
                    if let record = records.first {
                        DispatchQueue.main.async {
                            self?.currentUser = record
                            completion(record)
                        }
                    } else {
                        self?.log.error("error: returnUser() -> usuario nao existe")
                        completion(nil)
                    }
                case .failure(let error):
                    self?.log.error("error: returnUser() -> \(error.localizedDescription)")
                    completion(nil)
                }
            }
        } else {
            completion(nil)
        }
    }
    
    //helper para garantir a existentencia do user
    func ensureUser(completion: @escaping (CKRecord?) -> Void) {
        if let currentUser {
            completion(currentUser)
            return
        }
        
        returnUser { record in
            completion(record)
        }
    }
    
    //MARK: FRIEND REQUEST RELATED BASIC OPERATIONS
    
    // criar pedidos de amizade no Cloudkit
    func createFriendRequest(to toUserRecordID: CKRecord.ID, from fromUserRecordID: CKRecord.ID) {
        let requestRecord = CKRecord(recordType: "FriendRequests")
        
        checkFriendshipRequest(toUser: toUserRecordID) { [weak self] isAvailable in
            if isAvailable {
                if self?.currentUser != nil {
                    requestRecord["fromUser"] = CKRecord.Reference(recordID: fromUserRecordID, action: .deleteSelf)
                    requestRecord["toUser"] = CKRecord.Reference(recordID: toUserRecordID, action: .deleteSelf)
                    
                    requestRecord["status"] = "pending" as CKRecordValue
                    requestRecord["inviteToken"] = UUID().uuidString as CKRecordValue
                    
                    CloudKitService.shared.save(record: requestRecord) { result in
                        switch result {
                        case .success(let record):
                            self?.log.info("info: createFriendRequest() -> Friend request enviada: \(record)")
                        case .failure(let error):
                            self?.log.error("error: createFriendRequest() -> \(error.localizedDescription)")
                        }
                    }
                } else {
                    self?.log.error("error: createFriendRequest() -> erro ao mandar a mensagem")
                }
            } else {
                self?.log.error("error: createFriendRequest() -> não pode mandar outro")
            }
        }
    }
    
    //função para pedidos abertos
    func createOpenFriendRequest(completion: @escaping (String?) -> Void) {
        guard let currentUser else {
            log.error("createOpenFriendRequest() -> usuário atual não existe")
            completion(nil)
            return
        }
        
        let requestRecord = CKRecord(recordType: "FriendRequests")
        requestRecord["fromUser"] = CKRecord.Reference(recordID: currentUser.recordID, action: .none)
        requestRecord["status"] = "pending" as CKRecordValue
        let token = UUID().uuidString
        requestRecord["inviteToken"] = token as CKRecordValue
        
        CloudKitService.shared.save(record: requestRecord) { [weak self] result in
            switch result {
            case .success:
                completion(token)
            case .failure(let error):
                self?.log.error("error: createOpenFriendRequest() -> \(error.localizedDescription)")
                completion(nil)
            }
        }
    }
    
    
    //pedido para checar se amizade ja existe e evitar pedidos duplicados e spam
    func checkFriendshipRequest(toUser: CKRecord.ID, completion: @escaping (Bool) -> Void) {
        ensureUser { user in
            guard let user else {
                completion(false)
                return
            }

            let fromRef = CKRecord.Reference(recordID: user.recordID, action: .none)
            let toRef = CKRecord.Reference(recordID: toUser, action: .none)
            
            let predicate = NSPredicate(
                format: "fromUser == %@ AND toUser == %@ AND status IN {'pending','accepted'}",
                fromRef, toRef
            )
            
            CloudKitService.shared.fetch(
                recordType: "FriendRequests",
                predicate: predicate
            ) { [weak self] result in
                switch result {
                case .success(let records):
                    completion(records.isEmpty) // true se não existe pedido ainda
                case .failure(let error):
                    self?.log.error("error: checkFriendshipRequest() -> \(error.localizedDescription)")
                    completion(false)
                }
            }
        }
    }
    
    //atualiza o status do pedido
    func updateFriendRequest(_ request: FriendRequest, status: FriendRequestStatus) {
        
        CloudKitService.shared.update(recordID: request.id, modify: { record in
            record["status"] = status.rawValue as CKRecordValue
        }) { [weak self] result in
            switch result {
            case .success(_):
                if status == FriendRequestStatus.accepted {
                    self?.addFriend(to: request.fromUser.recordID, friendID: request.toUser.recordID)
                    self?.addFriend(to: request.toUser.recordID, friendID: request.fromUser.recordID)
                    self?.log.info("info: updateFriendRequest() -> pedido aceito")
                } else {
                    self?.log.info("info: updateFriendRequest() -> pedido negado")
                }
                
                DispatchQueue.main.async {
                    self?.friendRequests.removeAll { $0.id == request.id }
                }
                
            case .failure(let error):
                self?.log.error("error: updateFriendRequest() -> \(error.localizedDescription)")
            }
        }
        
        userAndRequestInfo()
        
        
    }
    
    
    //adicionar amigo no banco
    private func addFriend(to userID: CKRecord.ID, friendID: CKRecord.ID) {
        CloudKitService.shared.update(recordID: userID, modify: { record in
            var friends = record["friends"] as? [CKRecord.Reference] ?? []
            let newRef = CKRecord.Reference(recordID: friendID, action: .none)
            if !friends.contains(newRef) {
                friends.append(newRef)
            }
            record["friends"] = friends as CKRecordValue
        }) { [weak self] result in
            if case .failure(let error) = result {
                self?.log.error("Erro ao atualizar amizades: \(error.localizedDescription)")
            }
        }
    }
    
    //retorna info de um usuário
    
    func fetchUserInfo(userRef: CKRecord.Reference, completion: @escaping (User?) -> Void) {
        let predicate = NSPredicate(format: "recordID == %@", userRef.recordID)
        CloudKitService.shared.fetch(recordType: "User", predicate: predicate) { [weak self] result
            in switch result
            { case .success(let records):
                if let record = records.first, let user = User(record: record) {
                    completion(user)
                    self?.log.info("info: fetchUserInfo() -> achou user \(user.name ?? "error na string")")
                }
                else {
                    self?.log.info("info: fetchUserInfo() -> nao achou o user")
                    completion(nil)
                } case .failure(let error): self?.log.error("error: fetchUserInfo() -> \(error.localizedDescription)")
                completion(nil)
            }
        }
    }
    
    //preencher o dicionario para acesso a info do usuário
    func userAndRequestInfo() {
        self.requests = [:] // limpa antes

        for req in friendRequests {
            fetchUserInfo(userRef: req.fromUser) { user in
                guard let user else { return }
                DispatchQueue.main.async {
                    self.requests[req] = user
                }
            }
        }
    }
    
    
    // função de buscar pedidos de amizade para UI
    func fetchFriendRequest() {
        ensureUser { user in
            guard let user else {
                self.friendRequests = []
                return
            }
            
            let userRef = CKRecord.Reference(recordID: user.recordID, action: .deleteSelf)
            let predicate = NSPredicate(format: "toUser == %@", userRef)
            
            CloudKitService.shared.fetch(
                recordType: "FriendRequests",
                predicate: predicate
            ) { [weak self] result in
                switch result {
                case .success(let records):
                    if records.isEmpty {
                        self?.log.info("info: fetchFriendRequest() -> nenhum pedido de amizade")
                        DispatchQueue.main.async {
                            self?.friendRequests = []
                        }
                    } else {
                        let requests: [FriendRequest] = records.compactMap(FriendRequest.init)

                        
                        DispatchQueue.main.async {
                            self?.friendRequests = requests
                            self?.log.info("info: fetchFriendRequest() -> pedidos carregados; count = \(requests.count)")

                        }
                    }
                case .failure(let error):
                    self?.log.error("error: fetchFriendRequest() -> \(error.localizedDescription)")
                }
            }
            
            self.userAndRequestInfo()
        }
    }
    
    //MARK: FRIEND REQUEST FROM DEEPLINK RELATED OPERATIONS
    
    //acha pedidos com o invite token do link
    func handleOpenFriendshipRequest(inviteToken: String, completion: @escaping (Bool) -> Void) {
        
        ensureUser { user in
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
                                self?.fetchUserInfo(userRef: updatedRecord["fromUser"] as! CKRecord.Reference) { user in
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
