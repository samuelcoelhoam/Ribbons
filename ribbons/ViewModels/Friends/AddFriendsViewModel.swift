//
//  AddFriendsViewModel.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 20/08/25.
//

import Foundation
import Contacts
import OSLog
import CloudKit


class AddFriendsViewModel: ObservableObject {
    @Published var contacts: [CNContact] = []
    @Published var registeredContacts: [RegisteredContact] = []
    @Published var unregisteredContacts: [CNContact] = []
    private var registeredUsersByPhone: [String: CKRecord.ID] = [:]
    @Published var friendRequests: [FriendRequest] = []
    @Published var selectedContact: CNContact? = nil
    @Published var currentUser: CKRecord? = nil
  
    
    private var registeredPhones: Set<String> = []
    private let log = Logger()
    
    init() {
        Task {
            await withCheckedContinuation { continuation in
                returnUser { _ in continuation.resume() }
            }
            fetchAllContacts()
//            fetchRegisteredPhones()
        }
    }
    
    
    //puxar contatos do usuário -> ja fiz pedido a permissão antes
    func fetchAllContacts() {
        let store = CNContactStore()
        
        let keyArray = [
            CNContactIdentifierKey,
            CNContactGivenNameKey,
            CNContactFamilyNameKey,
            CNContactPhoneNumbersKey,
            CNContactEmailAddressesKey,
            CNContactThumbnailImageDataKey
            
        ] as [CNKeyDescriptor]
        
        let request = CNContactFetchRequest(keysToFetch: keyArray)
        
        do {
            var fetched: [CNContact] = []
            try store.enumerateContacts(with: request) { contact, _ in
                fetched.append(contact)
            }
            
            let sorted = fetched.sorted {
                let name1 = "\($0.givenName) \($0.familyName)"
                let name2 = "\($1.givenName) \($1.familyName)"
                return name1.localizedCaseInsensitiveCompare(name2) == .orderedAscending
            }
            
            DispatchQueue.main.async {
                self.contacts = sorted
            }
            
        } catch {
            log.error("\(error.localizedDescription)")
        }
    }
    
    
    //voltar o usuário dele no CloudKit para eventuais pedidos de amizade que vão ser criados
    func returnUser(completion: @escaping (CKRecord?) -> Void) {
        if let userIdData = KeychainHelper.shared.read(service: "appleSignIn", account: "userId"),
           let userId = String(data: userIdData, encoding: .utf8) {
            
            let predicate = NSPredicate(format: "userId == %@", userId)
            CloudKitService.shared.fetch(
                recordType: "User",
                predicate: predicate
            ) { result in
                switch result {
                case .success(let records):
                    if let record = records.first {
                        DispatchQueue.main.async {
                            self.currentUser = record
                            completion(record)
                        }
                    } else {
                        print("error: usuário não existe")
                        completion(nil)
                    }
                case .failure(let error):
                    print("Erro ao buscar usuário: \(error)")
                    completion(nil)
                }
            }
        } else {
            completion(nil)
        }
    }

    // ver quais dos seus contatos já ta na app (CloudKit)
//    func fetchRegisteredPhones() {
//        let phones = contacts.compactMap { $0.phoneNumbers.first?.value.stringValue.digitsOnly() }
//        let predicate = NSPredicate(format: "phoneNumber IN %@", phones)
//        CloudKitService.shared.fetch(recordType: "User", predicate: predicate) { result in
//            switch result {
//            case .success(let records):
//                self.registeredUsersByPhone = Dictionary(uniqueKeysWithValues: records.compactMap { record in
//                    if let phone = record["phoneNumber"] as? String {
//                        return (phone, record.recordID)
//                    }
//                    return nil
//                })
//                self.splitContacts()
//            case .failure(let error):
//                print("Erro ao buscar usuários:", error)
//            }
//        }
//    }
    
    //separar os contatos de quem já ta no app e de quem não tá
    func splitContacts() {
        var registered: [RegisteredContact] = []
        var unregistered: [CNContact] = []
        
        for contact in contacts {
            if let phone = contact.phoneNumbers.first?.value.stringValue.digitsOnly(),
               let recordID = registeredUsersByPhone[phone] {
                registered.append(RegisteredContact(contact: contact, userRecordID: recordID))
            } else {
                unregistered.append(contact)
            }
        }
        
        self.registeredContacts = registered
        self.unregisteredContacts = unregistered
    }

    
    // criar pedidos de amizade no Cloudkit -> pode ser com remente (pedidos dentro app entre usuários que já existem) e sem remetente (pedidos abertos cujo token vai ser enviado por deeplink por whatsapp para usuários que ainda não foram cadastrados -> assim, ao terminar o cadastro eles podem acessar o inviteToken to convite e ser atualizados como os rementes.
    func createFriendRequest(to toUserRecordID: CKRecord.ID, from fromUserRecordID: CKRecord.ID) {
        let requestRecord = CKRecord(recordType: "FriendRequests")
        
        checkFriendshipRequest(toUser: toUserRecordID) { isAvailable in
            if isAvailable {
                if self.currentUser != nil {
                    requestRecord["fromUser"] = CKRecord.Reference(recordID: fromUserRecordID, action: .deleteSelf)
                    requestRecord["toUser"] = CKRecord.Reference(recordID: toUserRecordID, action: .deleteSelf)
                    
                    requestRecord["status"] = "pending" as CKRecordValue
                    requestRecord["inviteToken"] = UUID().uuidString as CKRecordValue
                    
                    CloudKitService.shared.save(record: requestRecord) { result in
                        switch result {
                        case .success(let record):
                            print("Friend request enviada: \(record)")
                        case .failure(let error):
                            print("Erro ao enviar friend request: \(error.localizedDescription)")
                        }
                    }
                } else {
                    print("error ao mandar mensagem")
                }
            } else {
                print("nao pode mandar outro")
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
        
        CloudKitService.shared.save(record: requestRecord) { result in
            switch result {
            case .success:
                completion(token)
            case .failure(let error):
                print("Erro ao criar convite aberto: \(error.localizedDescription)")
                completion(nil)
            }
        }
    }
    
    // função de buscar pedidos de amizade para UI
    func fetchFriendRequest() {
        returnUser { userID in
            guard let userID else {
                print("⚠️ Usuário não encontrado no CloudKit")
                return
            }
            
            let userRef = CKRecord.Reference(recordID: userID.recordID, action: .deleteSelf)
            let predicate = NSPredicate(format: "toUser == %@", userRef)
            
            CloudKitService.shared.fetch(
                recordType: "FriendRequests",
                predicate: predicate
            ) { result in
                switch result {
                case .success(let records):
                    if records.isEmpty {
                        print("Nenhum pedido de amizade encontrado")
                        DispatchQueue.main.async {
                            self.friendRequests = []
                        }
                    } else {
                        let requests = records.compactMap { record -> FriendRequest? in
                            guard
                                let fromRef = record["fromUser"] as? CKRecord.Reference,
                                let toRef = record["toUser"] as? CKRecord.Reference,
                                let statusStr = record["status"] as? String,
                                let token = record["inviteToken"] as? String,
                                let status = FriendRequestStatus(rawValue: statusStr)
                            else { return nil }
                            
                            return FriendRequest(
                                id: record.recordID,
                                fromUser: fromRef.recordID,
                                toUser: toRef.recordID,
                                date: record.creationDate ?? Date(),
                                status: status,
                                inviteToken: token
                            )
                        }
                        
                        DispatchQueue.main.async {
                            self.friendRequests = requests
                            print("Convites carregados: \(requests.count)")
                        }
                    }
                case .failure(let error):
                    print("Erro ao buscar convites: \(error.localizedDescription)")
                }
            }
        }
    }
    
    //acha pedidos com o invite token do link
    func handleOpenFriendshipRequest(inviteToken: String, completion: @escaping (Bool) -> Void) {
        guard let currentUser = currentUser else {
            log.error("error: handleOpenFriendshipRequest() -> usuário atual não existe")
            completion(false)
            return
        }
        
        let predicate = NSPredicate(format: "inviteToken == %@", inviteToken)
        
        CloudKitService.shared.fetch(
            recordType: "FriendRequests",
            predicate: predicate
        ) { result in
            switch result {
            case .success(let records):
                guard let requestRecord = records.first else {
                    self.log.warning("Nenhum pedido encontrado para o token \(inviteToken)")
                    completion(false)
                    return
                }
                
                CloudKitService.shared.update(
                    recordID: requestRecord.recordID,
                    modify: { record in
                        record["toUser"] = CKRecord.Reference(recordID: currentUser.recordID,
                                                              action: .deleteSelf)
                    },
                    completion: { result in
                        switch result {
                        case .success:
                            self.log.info("success: usuário atualizado")
                            completion(true)
                        case .failure(let error):
                            self.log.error("error: handleOpenFriendshipRequest() -> \(error.localizedDescription)")
                            completion(false)
                        }
                    }
                )
                
            case .failure(let error):
                self.log.error("Erro ao buscar convites: \(error.localizedDescription)")
                completion(false)
            }
        }
    }


    
    //pedido para checar se amizade ja existe e evitar pedidos duplicados e spam
    func checkFriendshipRequest(toUser: CKRecord.ID, completion: @escaping (Bool) -> Void) {
        guard let currentUser = currentUser else {
            log.error("error: checkFriendshipRequest() -> usuário atual não existe")
            completion(false)
            return
        }
        
        let fromRef = CKRecord.Reference(recordID: currentUser.recordID, action: .none)
        
        let toRef = CKRecord.Reference(recordID: toUser, action: .none)
        let predicate = NSPredicate(
            format: "fromUser == %@ AND toUser == %@ AND status IN {'pending','accepted'}",
            fromRef, toRef
        )
        
        CloudKitService.shared.fetch(
            recordType: "FriendRequests",
            predicate: predicate
        ) { result in
            switch result {
            case .success(let records):
                completion(records.isEmpty)
            case .failure(let error):
                print("Erro ao buscar convites: \(error.localizedDescription)")
                completion(false)
            }
        }
    }

    

    //aceitar o pedido de alguem
    func acceptFriendRequest(_ request: FriendRequest) {

        CloudKitService.shared.update(recordID: request.id, modify: { record in
            record["status"] = FriendRequestStatus.accepted.rawValue as CKRecordValue
        }) { result in
            switch result {
            case .success(let updatedRequest):
                print("Pedido aceito: \(updatedRequest.recordID)")
                
                // 2. Atualiza o fromUser adicionando o toUser
                CloudKitService.shared.update(recordID: request.fromUser, modify: { record in
                    var friends = record["friends"] as? [CKRecord.Reference] ?? []
                    let toRef = CKRecord.Reference(recordID: request.toUser, action: .none)
                    if !friends.contains(toRef) {
                        friends.append(toRef)
                    }
                    record["friends"] = friends as CKRecordValue
                }) { result in
                    if case .failure(let error) = result {
                        print("Erro ao atualizar fromUser: \(error.localizedDescription)")
                    }
                }
                
                CloudKitService.shared.update(recordID: request.toUser, modify: { record in
                    var friends = record["friends"] as? [CKRecord.Reference] ?? []
                    let fromRef = CKRecord.Reference(recordID: request.fromUser, action: .none)
                    if !friends.contains(fromRef) {
                        friends.append(fromRef)
                    }
                    record["friends"] = friends as CKRecordValue
                }) { result in
                    if case .failure(let error) = result {
                        print("Erro ao atualizar toUser: \(error.localizedDescription)")
                    }
                }
                
                DispatchQueue.main.async {
                    self.friendRequests.removeAll { $0.id == request.id }
                }
                
            case .failure(let error):
                print("Erro ao aceitar convite: \(error.localizedDescription)")
            }
        }
    }
    
    // recusar o pedido de alguem
    func denyFriendRequest(_ request: FriendRequest) {
        CloudKitService.shared.update(recordID: request.id, modify: { record in
            record["status"] = FriendRequestStatus.denied.rawValue as CKRecordValue
        }) { result in
            switch result {
            case .success(let updated):
                print("Pedido recusado: \(updated.recordID)")
                DispatchQueue.main.async {
                    self.friendRequests.removeAll { $0.id == request.id }
                }
            case .failure(let error):
                print("Erro ao recusar convite: \(error.localizedDescription)")
            }
        }
    }

    func handleDeeplink(url: URL) {
        print("Recebi Universal Link:", url.absoluteString)
        
        if url.pathComponents.contains("invite"),
           let token = url.pathComponents.last {
            handleOpenFriendshipRequest(inviteToken: token) { result in
                if result {
                    print("ebaaaa")
                } else {
                    print("aaa :(")
                }
            }
        }
    }


}
