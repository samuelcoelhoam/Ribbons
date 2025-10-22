//
//  FlashFeedViewModel.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 17/10/25.
//

import SwiftUI
import CloudKit

@MainActor
class FlashFeedViewModel: ObservableObject {
    @Published var flashesByUser: [UserFlashes] = []
    @Published var currentUserIndex: Int = 0
    @Published var currentFlashIndex: Int = 0
    @Published var isLoading: Bool = false
    
    let userRepository: UserRepository
    
    init(userRepository: UserRepository) {
        self.userRepository = userRepository
        
        NotificationCenter.default.addObserver(
            forName: .flashFeedDidChange,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.reloadFlashes()
        }
    }

    
    func reloadFlashes() {
        print("🔄 Recebida notificação de mudança no CloudKit, recarregando feed...")
        loadFlashesFeed()
    }

    func removeFlash(_ flash: Flash) {
        if let userIndex = flashesByUser.firstIndex(where: { $0.user.recordID == flash.user.recordID }) {
            var userFlashes = flashesByUser[userIndex]
            userFlashes.flashes.removeAll { $0.id == flash.id }
            flashesByUser[userIndex] = userFlashes
        }
    }
    
    // MARK: - Carregar Flashes
    
//    func loadAllFlashes() {
//        guard let currentUser = userRepository.currentUser else {
//            print("⚠️ FlashFeedViewModel: Usuário atual não encontrado")
//            return
//        }
//        
//        isLoading = true
//        
//        // Cria lista de referências (usuário + amigos)
//        var allRefs: [CKRecord.Reference] = [
//            CKRecord.Reference(recordID: currentUser.recordID, action: .none)
//        ]
//        
//        allRefs.append(contentsOf: userRepository.friends.map {
//            CKRecord.Reference(recordID: $0.recordID, action: .none)
//        })
//        
//        // Predicate: flashes do usuário e dos amigos
//        let predicate = NSPredicate(format: "user IN %@", allRefs)
//        let sort = NSSortDescriptor(key: "date", ascending: false)
//        
//        CloudKitService.shared.fetch(
//            recordType: "Flash",
//            predicate: predicate
//        ) { result in
//            DispatchQueue.main.async {
//                self.isLoading = false
//                
//                switch result {
//                case .success(let records):
//                    let flashes = records.map { Flash(record: $0) }
//                    self.groupFlashesByUser(flashes)
//                    
//                    CloudKitService.shared.subscribeToFlashes(for: allRefs)
//
//                case .failure(let error):
//                    print("Erro ao carregar flashes: \(error.localizedDescription)")
//                    self.flashesByUser = []
//                }
//            }
//        }
//    }
    
    func loadFlashesFeed() {
        // 1. Certifica-se de que o usuário atual foi carregado
        guard let currentUser = userRepository.currentUser else {
            print("⚠️ loadFlashesFeed() -> currentUser ainda não carregado")
            userRepository.ensureUser { user in
                if user != nil {
                    self.loadFlashesFeed()
                }
            }
            return
        }
        
        isLoading = true
        
        // 2. Monta lista de referências: usuário + amigos
        var allRefs: [CKRecord.Reference] = [
            CKRecord.Reference(recordID: currentUser.recordID, action: .none)
        ]
        
        let friendRefs = userRepository.friends.map {
            CKRecord.Reference(recordID: $0.recordID, action: .none)
        }
        
        allRefs.append(contentsOf: friendRefs)
        
        // 3. Cria o predicate e ordenação
        let predicate = NSPredicate(format: "user IN %@", allRefs)
        let sort = NSSortDescriptor(key: "date", ascending: false)
        
        print("📡 loadFlashesFeed() -> Buscando flashes de \(allRefs.count) pessoas (usuário + amigos)")
        
        // 4. Busca os flashes do CloudKit
        CloudKitService.shared.fetch(
            recordType: "Flash",
            predicate: predicate
        ) { result in
            DispatchQueue.main.async {
                self.isLoading = false
                
                switch result {
                case .success(let records):
                    let flashes = records.map { Flash(record: $0) }
                    let now = Date()
                    
                    // 5. Filtra flashes com menos de 24h
                    let validFlashes = flashes.filter { flash in
                        return now.timeIntervalSince(flash.date) < 24 * 60 * 60
                    }
                    
                    // 6. Identifica e apaga flashes expirados
                    let expiredFlashes = flashes.filter { !validFlashes.contains($0) }
                    if !expiredFlashes.isEmpty {
                        print("🗑️ loadFlashesFeed() -> Apagando \(expiredFlashes.count) flashes expirados")
                        for flash in expiredFlashes {
                            CloudKitService.shared.delete(recordID: flash.id) { result in
                                switch result {
                                case .success:
                                    print("✅ Flash expirado apagado: \(flash.id.recordName)")
                                    self.removeFlash(flash)
                                case .failure(let error):
                                    print("❌ Erro ao apagar flash expirado: \(error.localizedDescription)")
                                }
                            }
                        }
                    }
                    
                    // 7. Agrupa flashes válidos por usuário e atualiza o feed
                    self.groupFlashesByUser(validFlashes)
                    print("✅ loadFlashesFeed() -> Flashes válidos carregados: \(validFlashes.count)")
                    
                    // 8. Garante que as notificações do CloudKit estão configuradas
                    CloudKitService.shared.subscribeToFlashes(for: allRefs)
                    
                case .failure(let error):
                    print("❌ loadFlashesFeed() -> Erro ao carregar flashes: \(error.localizedDescription)")
                    self.flashesByUser = []
                }
            }
        }
    }

    // MARK: - Agrupar Flashes
    
    private func groupFlashesByUser(_ flashes: [Flash]) {
        let grouped = Dictionary(grouping: flashes, by: { $0.user })
            .sorted { a, b in
                let aDate = a.value.first?.date ?? .distantPast
                let bDate = b.value.first?.date ?? .distantPast
                return aDate > bDate
            }
        
        self.flashesByUser = grouped.map { UserFlashes(
            user: $0.key,
            flashes: $0.value.sorted { $0.date < $1.date }
        )}
    }
    
    func insertFlash(_ newFlash: Flash) {
        // 1. Verifica se o usuário já existe na lista
        if let userIndex = flashesByUser.firstIndex(where: { $0.user.recordID == newFlash.user.recordID }) {
            var userFlashes = flashesByUser[userIndex]
            
            // 2. Insere o novo flash de forma ordenada (mais recente primeiro)
            userFlashes.flashes.append(newFlash)
            userFlashes.flashes.sort { $0.date < $1.date } // garante consistência caso algo chegue fora de ordem

            // 3. Substitui o grupo atualizado
            flashesByUser[userIndex] = userFlashes
        } else {
            // 4. Cria novo grupo se o usuário não existir
            let newGroup = UserFlashes(user: newFlash.user, flashes: [newFlash])
            flashesByUser.append(newGroup)
        }
        
        // 5. Reordena os grupos, como em groupFlashesByUser
        flashesByUser.sort { a, b in
            let aDate = a.flashes.first?.date ?? .distantPast
            let bDate = b.flashes.first?.date ?? .distantPast
            return aDate > bDate
        }
    }
    
    // MARK: - Navegação entre Flashes
    
    func nextFlash() {
        guard !flashesByUser.isEmpty else { return }
        
        let flashes = flashesByUser[currentUserIndex].flashes
        if currentFlashIndex + 1 < flashes.count {
            currentFlashIndex += 1
        } else {
            nextUser()
        }
    }
    
    func previousFlash() {
        guard !flashesByUser.isEmpty else { return }
        
        if currentFlashIndex > 0 {
            currentFlashIndex -= 1
        } else if currentUserIndex > 0 {
            currentUserIndex -= 1
            currentFlashIndex = flashesByUser[currentUserIndex].flashes.count - 1
        }
    }
    
    func nextUser() {
        if currentUserIndex + 1 < flashesByUser.count {
            currentUserIndex += 1
            currentFlashIndex = 0
        } else {
            currentUserIndex = 0
            currentFlashIndex = 0
        }
    }
    
    func currentFlash() -> Flash? {
        guard !flashesByUser.isEmpty,
              currentUserIndex < flashesByUser.count,
              currentFlashIndex < flashesByUser[currentUserIndex].flashes.count
        else {
            return nil
        }
        return flashesByUser[currentUserIndex].flashes[currentFlashIndex]
    }
    
    // MARK: - Utilitários
    
    func userName(for ref: CKRecord.Reference) -> String {
        if let friend = userRepository.friends.first(where: { $0.recordID == ref.recordID }) {
            return friend.name ?? ""
        }
        
        if ref.recordID == userRepository.currentUser?.recordID {
            return "Você"
        }
        
        return "Usuário"
    }
    
    func updateViewedStatus(for flash: Flash?) {
        guard let flash = flash,
              let currentUser = userRepository.currentUser else { return }

        let currentUserRef = CKRecord.Reference(recordID: currentUser.recordID, action: .none)

        // Evita duplicar o viewer localmente
        guard !flash.viewedBy.contains(where: { $0.recordID == currentUserRef.recordID }) else { return }

        CloudKitService.shared.addViewer(toFlash: flash, viewer: currentUserRef) { result in
            switch result {
            case .success(let updatedFlash):
                DispatchQueue.main.async {
                    self.replaceFlash(updatedFlash)
                }
            case .failure(let error):
                print("❌ Erro ao atualizar viewedBy: \(error.localizedDescription)")
            }
        }
    }
    
    

    // Sub-função auxiliar: substitui o flash localmente dentro do array

    private func replaceFlash(_ updatedFlash: Flash) {
        guard let userIndex = flashesByUser.firstIndex(where: { $0.user.recordID == updatedFlash.user.recordID }) else { return }
        guard let flashIndex = flashesByUser[userIndex].flashes.firstIndex(where: { $0.id == updatedFlash.id }) else { return }

        var userFlashes = flashesByUser[userIndex]
        var flashes = userFlashes.flashes
        flashes[flashIndex] = updatedFlash
        flashesByUser[userIndex] = UserFlashes(user: userFlashes.user, flashes: flashes)
    }

    func findNextUnviewedFlash(for user: CKRecord) -> (userIndex: Int, flashIndex: Int)? {
        for (userIndex, userFlashes) in flashesByUser.enumerated() {
            for (flashIndex, flash) in userFlashes.flashes.enumerated() {
                if !flash.viewedBy.contains(where: { $0.recordID == user.recordID }) {
                    return (userIndex, flashIndex)
                }
            }
        }
        return nil
    }

    func allFlashesViewed(for userFlashes: UserFlashes) -> Bool {
        guard let currentUser = userRepository.currentUser else { return false }
        for flash in userFlashes.flashes {
            if !flash.viewedBy.contains(where: { $0.recordID == currentUser.recordID }) {
                return false
            }
        }
        return true
    }

    
}
extension Notification.Name {
    static let flashFeedDidChange = Notification.Name("flashFeedDidChange")
}
