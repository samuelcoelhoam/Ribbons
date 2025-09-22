//
//  FriendRequestService.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 30/08/25.
//

import Foundation
import CloudKit
import os
import FirebaseFirestore

class FriendRequestService: ObservableObject{
    
    @Published var userRepository = UserRepository.shared
    @Published var matchRepository = MatchService.shared
    
    @Published var currentInvite: FriendRequest? = nil
    @Published var currentSender: User? = nil
    @Published var friendRequests: [FriendRequest] = []
    
    static let shared = FriendRequestService()
    
    public let log = Logger()
    
    init() {}
    
    init(currentSender: User, currentInvite: FriendRequest) {
        self.currentInvite = currentInvite
        self.currentSender = currentSender
    }
    
    //MARK: FRIEND REQUEST RELATED BASIC OPERATIONS
    
    // criar pedidos de amizade no Cloudkit
    func createFriendRequest(to toUserRecordID: CKRecord.ID, from fromUserRecordID: CKRecord.ID) {
        let requestRecord = CKRecord(recordType: "FriendRequests")
        
        checkFriendshipRequest(toUser: toUserRecordID) { [weak self] isAvailable in
            if isAvailable {
                if self?.userRepository.currentUser != nil {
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
                    self?.userRepository.ensureUser { result in
                        print()
                    }
                }
            } else {
                self?.log.error("error: createFriendRequest() -> não pode mandar outro")
            }
        }
    }
    
    // criar chat assim que gera amizade
    private func createChat(between user1: CKRecord.ID, and user2: CKRecord.ID, chatId: String) {
        let db = Firestore.firestore()
        
        let chat = Chat(
            id: chatId,
            userIds: [user1.recordName, user2.recordName],
            messages: [] // inicia vazio
        )
        
        do {
            try db.collection("chats").document(chatId).setData(from: chat) { error in
                if let error = error {
                    self.log.error("error: createChat() -> \(error.localizedDescription)")
                } else {
                    self.log.info("info: createChat() -> Chat criado com id \(chatId)")
                }
            }
        } catch {
            self.log.error("error: createChat() -> Falha ao codificar Chat: \(error.localizedDescription)")
        }
    }
    
    //função para pedidos abertos
    func createChatCloudKit(between user1: CKRecord.ID, and user2: CKRecord.ID, chatId: String) {
        
        let requestRecord = CKRecord(recordType: "Chat")
        requestRecord["id"] = chatId
        requestRecord["userIds"] = [user1.recordName, user2.recordName]

        CloudKitService.shared.save(record: requestRecord) { [weak self] result in
            switch result {
            case .success: break

            case .failure(let error):
                self?.log.error("error: createOpenFriendRequest() -> \(error.localizedDescription)")
            }
        }
    }
    
    //função para pedidos abertos
    func createOpenFriendRequest(completion: @escaping (String?) -> Void) {
        guard let currentUser = userRepository.currentUser else {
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
        userRepository.ensureUser { user in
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
                    completion(records.isEmpty)
                case .failure(let error):
                    self?.log.error("error: checkFriendshipRequest() -> \(error.localizedDescription)")
                    completion(false)
                }
            }
        }
    }
    
    //atualiza o status do pedido
    func updateFriendRequest(_ request: FriendRequest, status: FriendRequestStatus) {
        let chatId = UUID().uuidString

        CloudKitService.shared.update(recordID: request.id, modify: { record in
            record["status"] = status.rawValue as CKRecordValue
        }) { [weak self] result in
            switch result {
            case .success(_):
                if status == FriendRequestStatus.accepted {
                    self?.addFriend(to: request.fromUser.recordID, friendID: request.toUser.recordID)
                    self?.addFriend(to: request.toUser.recordID, friendID: request.fromUser.recordID)
                    self?.createChat(between: request.fromUser.recordID, and: request.toUser.recordID, chatId: chatId)
                    self?.createChatCloudKit(between: request.fromUser.recordID, and: request.toUser.recordID, chatId: chatId)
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
    
    //tira amigo do banco
    func removeFriend(userID: CKRecord.ID, friendID: CKRecord.ID) {
        
        CloudKitService.shared.update(recordID: userID) { record in
            if var friends = record["friends"] as? [CKRecord.Reference] {
                friends.removeAll { $0.recordID == friendID }
                record["friends"] = friends as CKRecordValue
            }
        } completion: { result in
            switch result {
            case .success(let updatedUser):
                self.log.info("info: removeFriend() -> Removido \(friendID.recordName) da lista de \(updatedUser.recordID.recordName)")
                CloudKitService.shared.update(recordID: friendID) { friendRecord in
                    if var friends = friendRecord["friends"] as? [CKRecord.Reference] {
                        friends.removeAll { $0.recordID == userID }
                        friendRecord["friends"] = friends as CKRecordValue
                    }
                } completion: { friendResult in
                    switch friendResult {
                    case .success(let updatedFriend):
                        self.log.info("info: removeFriend() -> Removido \(userID.recordName) da lista de \(updatedFriend.recordID.recordName)")
                        self.matchRepository.deleteMatch(withFriend: userID) { result in
                            switch result {
                            case .success(let success):
                                print("testeeee")
                            case .failure(let failure):
                                print("errorrrr")
                            }
                        }
                        
                    case .failure(let error):
                        self.log.error("error: removeFriend() -> Falha ao atualizar amigo: \(error.localizedDescription)")
                    }
                }
                
            case .failure(let error):
                self.log.error("error: removeFriend() -> Falha ao atualizar usuário: \(error.localizedDescription)")
            }
        }
    }
    
    // função de buscar pedidos de amizade para UI
    
    
    func fetchFriendRequest(completion: @escaping ([FriendRequestNotification]) -> Void) {
        userRepository.ensureUser { user in
            guard let user else {
                self.friendRequests = []
                completion([])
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
                    let requests: [FriendRequest] = records.compactMap(FriendRequest.init)
                    DispatchQueue.main.async {
                        self?.friendRequests = requests
                        self?.log.info("info: fetchFriendRequest() -> pedidos carregados; count = \(requests.count)")
                        
                        // Buscar informações dos usuários para cada request
                        var notificationables: [FriendRequestNotification] = []
                        let group = DispatchGroup()
                        
                        for req in requests {
                            group.enter()
                            self?.userRepository.fetchUserInfo(userRef: req.fromUser) { sender in
                                if let sender = sender {
                                    let notification = FriendRequestNotification(request: req, sender: sender)
                                    notificationables.append(notification)
                                }
                                group.leave()
                            }
                        }
                        
                        group.notify(queue: .main) {
                            completion(notificationables)
                        }
                    }
                    
                case .failure(let error):
                    self?.log.error("error: fetchFriendRequest() -> \(error.localizedDescription)")
                    completion([])
                }
            }
        }
    }
    
}
