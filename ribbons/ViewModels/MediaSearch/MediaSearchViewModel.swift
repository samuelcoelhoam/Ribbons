//
//  MediaSearchViewModel.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 18/09/25.
//

import Foundation
import Combine
import CloudKit

protocol MediaSearchService {
    associatedtype Item: Identifiable
    
    func search(query: String) -> AnyPublisher<[Item], Error>
}

class MediaSearchViewModel: ObservableObject {
    @Published var query: String = ""
    @Published var category: MediaCategory = .book
    @Published var results: [any MediaItem] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var userRepository = UserRepository.shared
    @Published var backgroundService = BackgroundSyncService.shared
    
    var database = CloudKitService.shared
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        setupSearch()
    }
    
    @MainActor func save(media: MediaItem, completion: @escaping (Bool) -> Void) {
        if let _ = userRepository.currentUser {
            backgroundService.saveSingularInterest(media: media) { success in
                completion(success)
            }
        } else {
            userRepository.ensureUser { result in
                if result != nil {
                    self.save(media: media, completion: completion)
                } else {
                    completion(false)
                }
            }
        }
    }



    
    func setupSearch() {
        Publishers.CombineLatest($query, $category)
            .debounce(for: .milliseconds(400), scheduler: RunLoop.main)
            .removeDuplicates { lhs, rhs in
                lhs.0 == rhs.0 && lhs.1 == rhs.1
            }
            .filter { !$0.0.isEmpty }
            .sink { [weak self] (term, category) in
                self?.performSearch(term: term, category: category)
            }
            .store(in: &cancellables)
    }
    
    func performSearch(term: String, category: MediaCategory) {
        isLoading = true
        errorMessage = nil
        
        MediaSearchCoordinator.shared.search(category: category, query: term)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case let .failure(error) = completion {
                    self?.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] items in
                self?.results = items
            }
            .store(in: &cancellables)
    }
}



class MediaSearchCoordinator {
    static let shared = MediaSearchCoordinator()
    
    func search(category: MediaCategory, query: String) -> AnyPublisher<[any MediaItem], Error> {
        switch category {
        case .book:
            return OpenLibraryService.shared.searchBooks(query: query)
                .map { items in
                    items.map { $0.toBook() }
                }
                .eraseToAnyPublisher()
            
        case .artist:
            return AppleMusicService.shared.searchArtists(query: query)
                .map { tracks in
                    tracks.map { $0.toArtistData()}
                }
                .eraseToAnyPublisher()
        case .game:
            return IGDBService.shared.searchGames(query: query)
                .map { tracks in
                    tracks.map { $0.toGameData()}
                }
                .eraseToAnyPublisher()
        case .album:
            return AppleMusicService.shared.searchAlbum(query: query)
                .map { tracks in
                    tracks.map { $0.toAlbumData()}
                }
                .eraseToAnyPublisher()
            
        default:
            return Just<[any MediaItem]>([])
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }
    }
}
