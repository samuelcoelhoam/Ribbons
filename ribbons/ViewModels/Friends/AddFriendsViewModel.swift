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

enum FriendRequestStatus: String {
    case pending = "pending"
    case accepted = "accepted"
    case denied = "denied"
}

struct RegisteredContact {
    let contact: CNContact
    let userRecordID: CKRecord.ID
}

struct FriendRequest {
    let id: CKRecord.ID
    let fromUser: CKRecord.ID
    let toUser: CKRecord.ID
    let date: Date
    let status: FriendRequestStatus
}


class AddFriendsViewModel: ObservableObject {
    @Published var contacts: [CNContact] = []
    @Published var registeredContacts: [RegisteredContact] = []
    @Published var unregisteredContacts: [CNContact] = []
    @Published var friendRequests: [FriendRequest] = []
    @Published var selectedContact: CNContact? = nil
    @Published var currentUser: CKRecord.ID? = nil
  
    
    private var registeredPhones: Set<String> = []
    private let log = Logger()
    
    init() {
        Task {
            returnUser { result in
                print("result")
            }
            fetchAllContacts()
            fetchRegisteredPhones()
        }
    }
    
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
    
    
    func returnUser(completion: @escaping (CKRecord.ID?) -> Void) {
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
                            self.currentUser = record.recordID
                            completion(record.recordID)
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

    
    func returnUsername() -> String {
        return UserDefaults.standard.string(forKey: "username") ?? ""
    }
        
    private var registeredUsersByPhone: [String: CKRecord.ID] = [:]

    func fetchRegisteredPhones() {
        let predicate = NSPredicate(value: true)
        CloudKitService.shared.fetch(recordType: "User", predicate: predicate, resultsLimit: 100) { result in
            switch result {
            case .success(let records):
                self.registeredUsersByPhone = Dictionary(uniqueKeysWithValues: records.compactMap { record in
                    if let phone = record["phoneNumber"] as? String {
                        return (phone, record.recordID)
                    }
                    return nil
                })
                self.splitContacts()
            case .failure(let error):
                print("Erro ao buscar usuários:", error)
            }
        }
    }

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

    
    func sendFriendRequest(to toUserRecordID: CKRecord.ID) {
        let requestRecord = CKRecord(recordType: "FriendRequests")
        
        let requests : [CKRecord.ID] = []
        
        checkFriendshipRequest { isAvailable in
            if isAvailable {
                if self.currentUser != nil {
                    requestRecord["fromUser"] = CKRecord.Reference(recordID: self.currentUser!, action: .none)
                    requestRecord["toUser"] = CKRecord.Reference(recordID: toUserRecordID, action: .none)
                    requestRecord["status"] = "pending" as CKRecordValue
                    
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
    
    func fetchFriendRequest() {
        returnUser { userID in
            guard let userID else {
                print("⚠️ Usuário não encontrado no CloudKit")
                return
            }
            
            let userRef = CKRecord.Reference(recordID: userID, action: .none)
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
                                let status = FriendRequestStatus(rawValue: statusStr)
                            else { return nil }
                            
                            return FriendRequest(
                                id: record.recordID,
                                fromUser: fromRef.recordID,
                                toUser: toRef.recordID,
                                date: record.creationDate ?? Date(),
                                status: status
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
    
    func checkFriendshipRequest(completion: @escaping (Bool) -> Void) {
        returnUser { userID in
            guard let userID else {
                print("⚠️ Usuário não encontrado no CloudKit")
                completion(false)
                return
            }
            
            let userRef = CKRecord.Reference(recordID: userID, action: .none)
            let predicate = NSPredicate(format: "fromUser == %@", userRef)
            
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
    }

    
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
                        print("❌ Erro ao atualizar toUser: \(error.localizedDescription)")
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




}
