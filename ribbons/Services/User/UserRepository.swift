//
//  UserRepository.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 02/09/25.
//

import Foundation
import CloudKit
import os
import SwiftData

@MainActor
class UserRepository: ObservableObject {
    @Published var currentUser: CKRecord? = nil
    @Published var currentUserID: String? = nil
    @Published var currentUserModel: User? = nil
    @Published var isLoadingUser = false
    @Published var friends: [User] = []
    
    var firebase = FirebaseService()
    
    public var log = Logger()
    
    static let shared = UserRepository()
    
    private var cacheManager: UserCacheManager?
    private var friendCacheManager: FriendCacheManager?
    private var interestCacheManager: InterestCacheManager?
    private var matchCacheManager: MatchCacheManager?

    func configureCache(context: ModelContext) {
        self.cacheManager = UserCacheManager(context: context)
        self.friendCacheManager = FriendCacheManager(context: context)
        self.interestCacheManager = InterestCacheManager(context: context)
    }

    
    init() {
        self.currentUserID = self.returnUserID()
        
        self.loadCurrentUser()
    }
    
    
    private func loadCurrentUser() {
        guard !isLoadingUser else { return }

        isLoadingUser = true
        returnUser { [weak self] record in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.isLoadingUser = false
                
                if let userRecord = record {
                    self.currentUser = userRecord
                    self.currentUserModel = User(record: userRecord)
                    self.fetchFriends(for: userRecord.recordID) { friends in
                        self.friends = friends
                        self.log.info("Friends carregados: \(friends.count)")
                    }
                } else if let model = self.currentUserModel {
                    self.fetchFriends(for: model.recordID) { friends in
                        self.friends = friends
                        self.log.info("Friends carregados via cache: \(friends.count)")
                    }
                } else {
                    self.log.error("Falha ao carregar usuário atual")
                }
            }
        }
    }

    
    func ensureUserModel(completion: @escaping (User?) -> Void) {
        if let currentUserModel = currentUserModel {
            completion(currentUserModel)
            return
        }
        
        if let currentUser = currentUser {
            self.currentUserModel = User(record: currentUser)
            completion(self.currentUserModel)
            return
        }
        
        ensureUser { [weak self] record in
            guard let self = self else {
                completion(nil)
                return
            }
            
            if let record = record {
                self.currentUserModel = User(record: record)
                completion(self.currentUserModel)
            } else {
                completion(nil)
            }
        }
    }
    
    func returnUserID() -> String? {
        if let userIdData = KeychainHelper.shared.read(service: "appleSignIn", account: "userId"),
           let userId = String(data: userIdData, encoding: .utf8) {
            return userId
        } else {
            return nil
        }
    }
    
    func returnUser(completion: @escaping (CKRecord?) -> Void) {
        guard let userId = returnUserID() else {
            completion(nil)
            return
        }

        if let cachedUser = cacheManager?.getCachedUser(by: userId) {
            self.currentUserModel = cachedUser
            completion(nil)
            return
        }

        CloudKitService.shared.fetch(
            recordType: "User",
            predicate: NSPredicate(format: "userId == %@", userId)
        ) { [weak self] result in
            switch result {
            case .success(let records):
                guard let record = records.first else {
                    completion(nil)
                    return
                }

                if let user = User(record: record) {
                    self?.currentUserModel = user
                    // 3️⃣ Salva no cache local
                    self?.cacheManager?.saveUser(user)
                }

                self?.currentUser = record
                completion(record)

            case .failure:
                completion(nil)
            }
        }
    }

    
    func ensureUser(completion: @escaping (CKRecord?) -> Void) {
         if let currentUser = currentUser {
             if currentUserModel == nil {
                 currentUserModel = User(record: currentUser)
             }
             completion(currentUser)
             return
         }
         
         // Evitar múltiplas chamadas simultâneas
         guard !isLoadingUser else {
             // Se já está carregando, aguardar o resultado atual
             DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                 self.ensureUser(completion: completion)
             }
             return
         }
         
         isLoadingUser = true
         returnUser { [weak self] record in
             DispatchQueue.main.async {
                 self?.isLoadingUser = false
                 
                 if let record = record {
                     // Garantir que o model seja criado
                     self?.currentUserModel = User(record: record)
                 }
                 
                 completion(record)
             }
         }
     }
    
    //dar refresh no user
    func refreshCurrentUser(completion: ((Bool) -> Void)? = nil) {
        returnUser { [weak self] record in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                if let userRecord = record {
                    self.currentUser = userRecord
                    self.currentUserID = self.returnUserID()
                    self.currentUserModel = User(record: userRecord) // Sempre recriar o model
                    
                    self.log.info("refreshCurrentUser() -> Usuário atualizado com sucesso")
                    completion?(true)
                } else {
                    self.log.error("refreshCurrentUser() -> Falha ao atualizar usuário (record nil)")
                    completion?(false)
                }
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
    
    //retorna info de um interesse + o usuario dono
    func fetchInterestInfo(userRef: CKRecord.Reference, completion: @escaping (InterestItem?) -> Void) {
        let predicate = NSPredicate(format: "recordID == %@", userRef.recordID)
        
        CloudKitService.shared.fetch(recordType: "Interest", predicate: predicate) { [weak self] result in
            switch result {
            case .success(let records):
                if let record = records.first {
                    if let owner = record["owner"] as? CKRecord.Reference {
                        CloudKitService.shared.fetch(recordID: owner.recordID) { result in
                            switch result {
                            case .success(let record):
                                if let user = User(record: record) {
                                    let interest = InterestItem(record: record, user: user)
                                    completion(interest)
                                }
                            case .failure :
                                completion(nil)
                            }
                        }
                    } else {
                        completion(nil)
                    }
                } else {
                    self?.log.info("info: fetchInterestInfo() -> nao achou o interesse")
                    completion(nil)
                }
            case .failure(let error):
                self?.log.error("error: fetchUserInfo() -> \(error.localizedDescription)")
                completion(nil)
            }
        }
    }
    
    func fetchFriends(for userId: CKRecord.ID, completion: @escaping ([User]) -> Void) {
        if let cached = friendCacheManager?.getCachedFriends(of: userId.recordName) {
            self.friends = cached
            completion(cached)
            refreshFriendsFromCloud(for: userId)
            return
        }
        refreshFriendsFromCloud(for: userId, completion: completion)
    }

    func refreshFriendsFromCloud(for userId: CKRecord.ID, completion: (([User]) -> Void)? = nil) {
        
        let predicate = NSPredicate(format: "recordID == %@", userId)
        
        CloudKitService.shared.fetch(recordType: "User", predicate: predicate, resultsLimit: 1) { result in
            switch result {
            case .success(let records):
                guard let userRecord = records.first else {
                    completion?([])
                    return
                }
                
                if let friendRefs = userRecord["friends"] as? [CKRecord.Reference] {
                    let friendIDs = friendRefs.map { $0.recordID }
                    
                    if friendIDs.isEmpty {
                        completion?([])
                        return
                    }
                    
                    
                    let predicate = NSPredicate(format: "recordID IN %@", friendIDs)
                    CloudKitService.shared.fetch(recordType: "User", predicate: predicate, resultsLimit: friendIDs.count) { result in
                        switch result {
                        case .success(let friendRecords):
                            let friends = friendRecords.compactMap(User.init(record:))
                            self.friends = friends
                            self.friendCacheManager?.saveFriends(friends, for: userId.recordName)
                            completion?(friends)
                        case .failure:
                            completion?([])
                        }
                    }
                } else {
                    completion?([])
                }
                
            case .failure:
                completion?([])
            }
        }
    }
    
    func fetchInterest(of user: User, completion: @escaping ([InterestItem]) -> Void) {
        let userID = user.recordID.recordName
        
        if let cached = interestCacheManager?.getCachedInterests(for: userID), !cached.isEmpty {
            log.debug("fetchInterest(of:) -> \(cached.count) interesses carregados via cache")
            completion(cached)
            
            refreshInterestsFromCloud(of: user)
            return
        }
        
        refreshInterestsFromCloud(of: user, completion: completion)
    }

    
    //buscar interesses de um usuario
    private func refreshInterestsFromCloud(of user: User, completion: (([InterestItem]) -> Void)? = nil) {
        let userRef = CKRecord.Reference(recordID: user.recordID, action: .none)
        let predicate = NSPredicate(format: "user == %@", userRef)

        log.debug("fetchFriendInterest() -> Buscando Interests de \(user.name ?? "ERROR") com predicate: \(predicate)")

        CloudKitService.shared.fetch(recordType: "Interest", predicate: predicate) { [weak self] result in
            switch result {
            case .success(let interestRecords):
                self?.log.debug("fetchFriendInterest() -> Interests encontrados: \(interestRecords.count) para \(user.name ?? "ERROR" )")


                for record in interestRecords {
                    let recordID = record.recordID.recordName
                    let displayName = record["displayName"] as? String ?? "sem displayName"
                    self?.log.debug("fetchFriendInterest() -> Amigo: \(user.name ?? "ERROR"), Interest ID: \(recordID), Nome: \(displayName)")
                }

                let interestItems = interestRecords.compactMap { InterestItem(record: $0, user: user) }


                for item in interestItems {
                    self?.log.debug("fetchFriendInterest() -> Item criado -> Amigo: \(user.name ?? "ERROR"), Interest ID: \(item.id), Nome: \(item.displayName ?? "ERROR")")
                }

                self?.log.debug("fetchFriendInterest() -> InterestItems criados: \(interestItems.count)")

                completion?(interestItems)

            case .failure(let error):
                self?.log.error("fetchFriendInterest() -> Erro ao buscar Interests de \(user.name ?? "ERROR"): \(error.localizedDescription)")
                completion?([])
            }
        }
    }

    //busca interesses de TODOS os amigos
    func fetchAllFriendsInterests(completion: @escaping ([InterestItem]) -> Void) {
        var allFriendsInterests: [InterestItem] = []
        let group = DispatchGroup()
        
        for friend in friends {
            group.enter()
            fetchInterest(of: friend) { interests in
                let itemsWithOwner = interests.map { interest -> InterestItem in
                    var newInterest = interest
                    newInterest.owner = friend
                    return newInterest
                }
                allFriendsInterests.append(contentsOf: itemsWithOwner)
                group.leave()
            }
        }
        
        group.notify(queue: .main) {
            completion(allFriendsInterests)
        }
    }
    
    //buscar um interesse por id
    func fetchInterest(id: CKRecord.ID, completion: @escaping (InterestItem?) -> Void) {
        let predicate = NSPredicate(format: "recordID == %@", id as CVarArg)

        log.debug("fetchInterest() -> Buscando Interest diretamente com predicate: \(predicate)")

        CloudKitService.shared.fetch(recordType: "Interest", predicate: predicate) { [weak self] result in
            switch result {
            case .success(let interestRecords):
                self?.log.debug("fetchInterest() -> Interests encontrados: \(interestRecords.count)")

                guard let record = interestRecords.first else {
                    self?.log.debug("fetchInterest() -> Nenhum Interest encontrado")
                    completion(nil)
                    return
                }

                let recordID = record.recordID.recordName
                let displayName = record["displayName"] as? String ?? "sem displayName"
                self?.log.debug("fetchInterest() -> Interest ID: \(recordID), displayName: \(displayName)")

                let interest = InterestItem(record: record, user: nil)
                self?.log.debug("fetchInterest() -> InterestItem criado: \(interest?.displayName ?? "error")")

                completion(interest)

            case .failure(let error):
                self?.log.error("fetchInterest() -> Erro ao buscar Interest: \(error.localizedDescription)")
                completion(nil)
            }
        }
    }
    
    //busca interesses a partir de refs
    func findInterest(records: [CKRecord.Reference], completion: @escaping ([InterestItem]) -> Void) {
        guard let currentUser = self.currentUser else {
            completion([])
            return
        }
        
        var interests: [InterestItem] = []
        let group = DispatchGroup()
        
        for userRef in records {
            if userRef.recordID != currentUser.recordID {
                group.enter()
                fetchInterestInfo(userRef: userRef) { result in
                    if let interest = result {
                        interests.append(interest)
                    }
                    group.leave()
                }
            }
        }
        
        group.notify(queue: .main) {
            completion(interests)
        }
    }
        
    // MARK: - Deletar apenas interesses do usuário atual
    func deleteInterests(of user: User, completion: @escaping (Bool) -> Void) {
        guard currentUser != nil else {
                log.error("deleteMyInterests() -> currentUser não definido")
                completion(false)
                return
            }
            
            let userRef = CKRecord.Reference(recordID: user.recordID, action: .none)
            let predicate = NSPredicate(format: "user == %@", userRef)
            
            CloudKitService.shared.deleteAll(recordType: "Interest", predicate: predicate) { [weak self] result in
                switch result {
                case .success(let deletedRecords):
                    self?.log.info("deleteMyInterests() -> Interesses deletados: \(deletedRecords.count)")
                    completion(true)
                case .failure(let error):
                    self?.log.error("deleteMyInterests() -> Erro: \(error.localizedDescription)")
                    completion(false)
                }
            }
        }
        
        // MARK: - Deletar apenas matches do usuário atual
    func deleteMatches(of user: User, completion: @escaping (Bool) -> Void) {
        guard currentUser != nil else {
                log.error("deleteMyMatches() -> currentUser não definido")
                completion(false)
                return
            }
            
            let userRef = CKRecord.Reference(recordID: user.recordID, action: .none)
            let predicate = NSPredicate(format: "users CONTAINS %@", userRef)
            
            CloudKitService.shared.deleteAll(recordType: "Match", predicate: predicate) { [weak self] result in
                switch result {
                case .success(let deletedRecords):
                    self?.log.info("deleteMyMatches() -> Matches deletados: \(deletedRecords.count)")
                    completion(true)
                case .failure(let error):
                    self?.log.error("deleteMyMatches() -> Erro: \(error.localizedDescription)")
                    completion(false)
                }
            }
        }
    
    func deleteSentFriendRequests(of user: User, completion: @escaping (Bool) -> Void) {
        guard currentUser != nil else {
                log.error("deleteMyMatches() -> currentUser não definido")
                completion(false)
                return
            }
            
            let userRef = CKRecord.Reference(recordID: user.recordID, action: .none)
            let predicate = NSPredicate(format: "fromUser == %@", userRef)
            
            CloudKitService.shared.deleteAll(recordType: "FriendRequests", predicate: predicate) { [weak self] result in
                switch result {
                case .success(let deletedRecords):
                    self?.log.info("deleteSentFriendRequests() -> FriendRequests deletados: \(deletedRecords.count)")
                    completion(true)
                case .failure(let error):
                    self?.log.error("deleteSentFriendRequests() -> Erro: \(error.localizedDescription)")
                    completion(false)
                }
            }
        }
    
    func deleteReceivedFriendRequests(of user: User, completion: @escaping (Bool) -> Void) {
        guard currentUser != nil else {
                log.error("deleteMyMatches() -> currentUser não definido")
                completion(false)
                return
            }
            
            let userRef = CKRecord.Reference(recordID: user.recordID, action: .none)
            let predicate = NSPredicate(format: "toUser == %@", userRef)
            
            CloudKitService.shared.deleteAll(recordType: "FriendRequests", predicate: predicate) { [weak self] result in
                switch result {
                case .success(let deletedRecords):
                    self?.log.info("deleteReceivedFriendRequests() -> FriendRequests deletados: \(deletedRecords.count)")
                    completion(true)
                case .failure(let error):
                    self?.log.error("deleteReceivedFriendRequests() -> Erro: \(error.localizedDescription)")
                    completion(false)
                }
            }
        }
    
    private func deleteAllFriendRequests(of user: User, completion: @escaping (Bool) -> Void) {
        let group = DispatchGroup()
        var success = true
        
        group.enter()
        deleteSentFriendRequests(of: user) { ok in
            if !ok { success = false }
            group.leave()
        }
        
        group.enter()
        deleteReceivedFriendRequests(of: user) { ok in
            if !ok { success = false }
            group.leave()
        }
        
        group.notify(queue: .main) {
            completion(success)
        }
    }
    
    // MARK: - Remover o usuário deletado do array de amigos dos outros
    private func removeCurrentUserFromFriends(completion: @escaping (Bool) -> Void) {
        guard let currentUser = currentUserModel else {
            log.error("removeCurrentUserFromFriends() -> currentUser não definido")
            completion(false)
            return
        }
        
        let _ = CKRecord.Reference(recordID: currentUser.recordID, action: .none)
        let group = DispatchGroup()
        var success = true
        
        for friend in friends {
            group.enter()
            

            CloudKitService.shared.fetch(recordID: friend.recordID) { result in
                switch result {
                case .success(let record):

                    if var friendRefs = record["friends"] as? [CKRecord.Reference] {
                        friendRefs.removeAll { $0.recordID == currentUser.recordID }
                        record["friends"] = friendRefs
                    }
                    

                    CloudKitService.shared.save(record: record) { saveResult in
                        switch saveResult {
                        case .success:
                            self.log.info("removeCurrentUserFromFriends() -> Removido de \(friend.name ?? "Amigo")")
                        case .failure(let error):
                            self.log.error("removeCurrentUserFromFriends() -> Falha ao salvar amigo \(friend.name ?? "erro"): \(error.localizedDescription)")
                            success = false
                        }
                        group.leave()
                    }
                    
                case .failure(let error):
                    self.log.error("removeCurrentUserFromFriends() -> Falha ao buscar amigo \(friend.name ?? "erro"): \(error.localizedDescription)")
                    success = false
                    group.leave()
                }
            }
        }
        
        group.notify(queue: .main) {
            completion(success)
        }
    }


        
        // MARK: - Apagar tudo
        func deleteAllMyData(completion: @escaping (Bool) -> Void) {
            
            guard let currentUser = currentUserModel else {
                log.error("deleteMyMatches() -> currentUser não definido")
                completion(false)
                return
            }
            
            let group = DispatchGroup()
            var success = true
            
            group.enter()
            deleteInterests(of: currentUser) { ok in
                if !ok { success = false }
                group.leave()
            }
            
            group.enter()
            deleteMatches(of: currentUser) { ok in
                if !ok { success = false }
                group.leave()
            }
            
            group.notify(queue: .main) {
                completion(success)
            }
        }
    
    
    //MARK: Apagar Conta
    
    func clearUserDefaults() {
        if let appDomain = Bundle.main.bundleIdentifier {
            UserDefaults.standard.removePersistentDomain(forName: appDomain)
        }
        UserDefaults.standard.synchronize()
    }

    
    func deleteAccount(completion: @escaping (Bool) -> Void) {
        guard let currentUser = currentUserModel else {
            log.error("deleteAccount() -> currentUser não definido")
            completion(false)
            return
        }
        
        KeychainHelper.shared.clearAll()
        clearUserDefaults()
        
        firebase.deleteAllChats(forUserId: currentUser.userId)
        
        log.info("deleteAccount() -> Iniciando exclusão de conta \(currentUser.recordID.recordName)")
        
        deleteAllFriendRequests(of: currentUser) { [weak self] success in
            guard let self = self else { return }
            
            if !success {
                self.log.error("deleteAccount() -> Falha ao apagar FriendRequests")
                completion(false)
                return
            }
            
            self.deleteAllMyData { success in
                if !success {
                    self.log.error("deleteAccount() -> Falha ao apagar dados (matches/interesses)")
                    completion(false)
                    return
                }
                
                self.log.info("deleteAccount() -> Dados apagados, removendo usuário da lista de amigos...")
                
                self.removeCurrentUserFromFriends { success in
                    if !success {
                        self.log.error("deleteAccount() -> Falha ao remover usuário da lista de amigos")
                        completion(false)
                        return
                    }
                    
                    self.log.info("deleteAccount() -> Usuário removido dos amigos, deletando conta...")
                    
                    CloudKitService.shared.delete(recordID: currentUser.recordID) { result in
                        switch result {
                        case .success:
                            self.log.info("deleteAccount() -> Conta deletada com sucesso")
                            DispatchQueue.main.async {
                                self.currentUser = nil
                                self.currentUserModel = nil
                                self.currentUserID = nil
                                self.friends = []
                            }
                            completion(true)
                        case .failure(let error):
                            self.log.error("deleteAccount() -> Erro ao apagar conta: \(error, privacy: .public)")
                            completion(false)
                        }
                    }
                }
            }
        }
    }
    
    func deleteInterest(_ interest: InterestItem, completion: @escaping (Bool) -> Void) {
        let matchService = MatchService.shared
        
        matchService.deleteMatches(withInterest: interest.recordID) { success in
            if !success {
                self.log.error("deleteInterest() -> Erro ao deletar matches relacionados ao interesse \(interest.displayName ?? "sem nome")")
                completion(false)
                return
            }
            
            CloudKitService.shared.delete(recordID: interest.recordID) { [weak self] result in
                switch result {
                case .success:
                    self?.log.info("deleteInterest() -> Interesse e matches deletados com sucesso: \(interest.displayName ?? "sem nome")")
                    completion(true)
                case .failure(let error):
                    self?.log.error("deleteInterest() -> Erro ao deletar interesse: \(error.localizedDescription)")
                    completion(false)
                }
            }
        }
    }
    
    func refreshFriends(completion: ((Bool) -> Void)? = nil) {
        guard let currentUser = currentUser else {
            log.error("refreshFriends() -> currentUser não definido")
            completion?(false)
            return
        }
        
        // fix incorrect label: fetchFriends(for:)
        fetchFriends(for: currentUser.recordID) { [weak self] friends in
            DispatchQueue.main.async {
                self?.friends = friends
                self?.log.info("refreshFriends() -> Amigos atualizados: \(friends.count)")
                completion?(true)
            }
        }
    }
    
    func updateComment(for interest: InterestItem, newComment: String, completion: @escaping (Bool) -> Void) {
        CloudKitService.shared.update(recordID: interest.recordID, modify: { record in
            record["comment"] = newComment as CKRecordValue
        }, completion: { result in
            switch result {
            case .success:
                self.log.info("updateComment() -> Comentário atualizado em \(interest.displayName ?? "sem nome")")
                completion(true)
            case .failure(let error):
                self.log.error("updateComment() -> Falha ao atualizar comentário: \(error.localizedDescription)")
                completion(false)
            }
        })
    }
    
    func updateRating(for interest: InterestItem, rating: Int, completion: @escaping (Bool) -> Void) {
        CloudKitService.shared.update(recordID: interest.recordID, modify: { record in
            record["rate"] = rating as CKRecordValue
        }, completion: { result in
            switch result {
            case .success:
                self.log.info("updateRating() -> Rating atualizado em \(interest.displayName ?? "sem nome")")
                completion(true)
            case .failure(let error):
                self.log.error("updateRating() -> Falha ao atualizar rating: \(error.localizedDescription)")
                completion(false)
            }
        })
    }
}

