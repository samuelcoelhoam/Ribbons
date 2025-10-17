// // GenericModels.swift
// ribbons
//
// Created by Jessica Rodrigues on 14/08/25.


import Foundation
import CloudKit
import SwiftUI

//MARK: UI

enum Service: String, Codable, Identifiable {
    case appleMusic = "Apple Music"
    case spotify = "Spotify"
    case hardcover = "Hardcover"
    case steam = "Steam"
    case youtube = "Youtube"
    case googleBooks = "Google Books"
    case openLibrary = "Open Library"
    case twitch = "Twitch"
    case unknown = "Unknown"
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .appleMusic: return "Apple Music"
        case .hardcover: return "Hardcover"
        case .youtube: return "YouTube"
        case .steam: return "Steam"
        case .twitch: return "Twitch"
        case .openLibrary: return "OpenLibrary"
        case .spotify, .googleBooks, .unknown: return "??"
        }
    }
    
    var key: String {
        switch self {
        case .hardcover: "hardcoverKey"
        case .steam: "steamURL"
        case .youtube: "youtubeToken"
        case .twitch: "twitchToken"
        case .appleMusic, .googleBooks, .openLibrary, .spotify, .unknown: ""
        }
    }
    
    var keyChain: String {
        switch self {
        case .hardcover: "userKey"
        case .steam: "userURL"
        case .youtube: "userToken"
        case .twitch: "twitchToken"
        case .appleMusic, .googleBooks, .openLibrary, .spotify, .unknown: ""
        }
    }
    
    var permissionKey: String {
        switch self {
        case .hardcover: "bookPermission"
        case .steam: "gamePermission"
        case .youtube: "videoPermission"
        case .appleMusic: "musicPermission"
        case .googleBooks, .spotify, .unknown, .openLibrary, .twitch: ""
        }
    }
    
    var iconName: String {
        switch self {
        case .appleMusic: return "appleMusic"
        case .hardcover: return "hardcover"
        case .youtube: return "youtube"
        case .steam: return "steam"
        case .twitch: return "twitch"
        case .openLibrary: return "openLibrary"
        case .spotify, .googleBooks, .unknown: return "spotify"
        }
    }
    
    var attribuition: LocalizedStringKey {
        switch self {
        case .appleMusic: return "results powered by __Apple Music__"
        case .hardcover: return "results powered by __Hardcover__"
        case .youtube: return "results powered by __Youtube__"
        case .steam: return "results powered by __Steam__"
        case .twitch: return "results powered by __IGDB__"
        case .openLibrary: return "results powered by __OpenLibrary__"
        case .spotify, .googleBooks, .unknown : return "spotify"
        }
    }
    
    var isConnected: Bool {
        
        let status = UserDefaults.standard.permissionStatus(forKey: self.permissionKey)
        
        if status == .allowed {
            return true
        } else {
            return false
        }
    }
    
    var link: String {
        switch self {
        case .appleMusic: return "music://music.apple.com/library"
        case .hardcover: return "https://hardcover.app"
        case .youtube: return "https://www.youtube.com"
        case .steam: return "https://store.steampowered.com"
        case .twitch: return "https://www.igdb.com"
        case .openLibrary: return "https://openlibrary.org"
        case .spotify, .googleBooks, .unknown: return ""
        }
    }
}

//MARK: CLOUDKIT

enum MediaCategory: String, Codable, CaseIterable, Identifiable {
    var id: String { rawValue }
    case book
    case album
    case artist
    case track
    case video
    case channel
    case game

    var label: String {
        NSLocalizedString("\(rawValue)_label", comment: "")
    }

    var action: String {
        NSLocalizedString("\(rawValue)_action", comment: "")
    }

    var attribuition: String {
        NSLocalizedString("\(rawValue)_attribuition", comment: "")
    }

    var emptyTitle: String {
        NSLocalizedString("\(rawValue)_emptyTitle", comment: "")
    }

    var emptyIcon: String {
        switch self {
        case .book: return "book"
        case .album: return "music.note.list"
        case .artist: return "person.crop.square"
        case .track: return "music.note"
        case .video: return "play.rectangle"
        case .channel: return "tv"
        case .game: return "gamecontroller"
        }
    }

    var emptyDescription: String {
        NSLocalizedString("\(rawValue)_emptyDescription", comment: "")
    }
}

struct InterestItem: MediaItem {
    var owner: User?
    let recordID: CKRecord.ID
    let id: String
    let displayName: String?
    let details: [String]?
    let imageURL: String?
    let service: Service?
    let category: MediaCategory
    let date: Date
    let playCount : Int?
    var comment: String?
    var link: String?
    var rate: Int?
    
    init(
          owner: User? = nil,
          recordID: CKRecord.ID,
          id: String,
          displayName: String? = nil,
          details: [String]? = nil,
          imageURL: String? = nil,
          service: Service? = nil,
          category: MediaCategory,
          date: Date,
          comment: String? = nil,
          link: String? = nil,
          rate: Int? = nil
      ) {
          self.owner = owner
          self.recordID = recordID
          self.id = id
          self.displayName = displayName
          self.details = details
          self.imageURL = imageURL
          self.service = service
          self.category = category
          self.date = date
          self.playCount = 1
          self.comment = nil
          self.link = link
          self.rate = rate
      }
    

    init(from interest: Interest, owner: User) {
        self.owner = owner
        self.id = interest.id
        self.displayName = interest.displayName
        self.details = interest.details
        self.imageURL = interest.imageURL
        self.service = interest.service
        self.category = interest.category
        self.date = interest.date
        self.recordID = interest.recordID
        self.playCount = interest.playCount
        self.comment = nil
        self.link = interest.link
        self.rate = interest.rate
    }
    
    init?(record: CKRecord, user: User?) {
        let id = record.recordID.recordName
        
        guard let categoryString = record["category"] as? String,
              let category = MediaCategory(rawValue: categoryString),
              let displayName = record["displayName"] as? String,
              let comment = record["comment"] as? String?,
              let playCount = record["playCount"] as? Int,
              let date = record["date"] as? Date else {
            return nil
        }
        
        let link = record["link"] as? String
        let rate = record["rate"] as? Int
        
        self.owner = user
        self.id = id
        self.category = category
        self.displayName = displayName
        self.details = record["details"] as? [String] ?? []
        self.service = Service(rawValue: record["service"] as? String ?? "") ?? .unknown
        self.imageURL = record["imageURL"] as? String
        self.date = date
        self.recordID = record.recordID
        self.playCount = playCount
        self.comment = comment
        self.link = link
        self.rate = rate
    }

}


//MARK: UNIFYING

protocol MediaItem: DisplayableItem {
    var owner: User? { get }
    var id: String { get }
    var displayName: String? { get }
    var details: [String]? { get }
    var imageURL: String? { get }
    var service: Service? { get }
    var category: MediaCategory {get}
    var date: Date { get }
    var playCount : Int? { get }
    var comment: String? { get set }
    var link: String? { get }
    var rate: Int? { get set }
    
    func toInterest(owner: CKRecord.ID) -> Interest
}

extension MediaItem {

    func toInterest(owner: CKRecord.ID) -> Interest {
        Interest(
            id: self.id,
            user: CKRecord.Reference(recordID: owner, action: .none),
            displayName: self.displayName ?? "Unknown",
            details: self.details ?? ["\(category.rawValue.capitalized)"],
            imageURL: self.imageURL,
            service: self.service ?? .spotify,
            category: self.category,
            date: self.date,
            link: self.link,
            rate: self.rate ?? 0
        )
    }

}

extension Book: MediaItem {
    var owner: User? { nil }
    var displayName: String? { title ?? "Unknown" }
    var details: [String]? { authors ?? ["\(category.rawValue.capitalized)"] }
    var date: Date {Date.init()}
    var category: MediaCategory {.book}
    var playCount : Int? { 1 }
    var rate: Int? {
        get { nil }
        set {}
    }
}

extension GameData: MediaItem {
    var imageURL: String? { imageUrl }
    var owner: User? { nil }
    var displayName: String? { name }
    var details: [String]? { ["\(category.rawValue.capitalized)"] }
    var date: Date { Date() }
    var category: MediaCategory { .game }
    var playCount : Int? { 1 }
    var rate: Int? {
        get { nil }
        set {}
    }
}

extension ArtistData: MediaItem {
    var owner: User? { nil }
    var displayName: String? { name }
    var details: [String]? { [genre?.capitalized ?? "\(category.rawValue.capitalized)"] }
    var imageURL: String? { imageUrl }
    var date: Date {Date.init()}
    var category: MediaCategory {.artist}
    var playCount : Int? { 1 }
    var rate: Int? {
        get { nil }
        set {}
    }
}


extension AlbumData: MediaItem {
    var owner: User? { nil }
    var displayName: String? { name }
    var details: [String]? { [artist?.capitalized ?? "\(category.rawValue.capitalized)"] }
    var imageURL: String? { imageUrl }
    var date: Date {Date.init()}
    var category: MediaCategory {.album}
    var playCount : Int? { 1 }
    var rate: Int? {
        get { nil }
        set {}
    }
}

extension TrackData: MediaItem {
    var owner: User? { nil }
    var displayName: String? { name }
    var details: [String]? { [artist?.name.capitalized ?? "\(category.rawValue.capitalized)"] }
    var imageURL: String? { imageUrl }
    var date: Date {Date.init()}
    var category: MediaCategory {.track}
    var playCount : Int? { 1 }
    var rate: Int? {
        get { nil }
        set {}
    }
}


extension Video: MediaItem {
    var owner: User? { nil }
    var displayName: String? { title ?? "Unknown" }
    var details: [String]? { [channel?.name ?? "\(category.rawValue.capitalized)"] }
    var imageURL: String? { thumbnail }
    var date: Date {Date.init()}
    var category: MediaCategory {.video}
    var playCount : Int? { 1 }
    var rate: Int? {
        get { nil }
        set {}
    }
}

extension Channel: MediaItem {
    var owner: User? { nil }
    var displayName: String? {name ?? "Unknown" }
    var details: [String]? { ["\(category.rawValue.capitalized)"] }
    var imageURL: String? { icon }
    var date: Date {Date.init()}
    var category: MediaCategory {.channel}
    var playCount : Int? { 1 }
    var rate: Int? {
        get { nil }
        set {}
    }
}

//input manual
extension BookItem {
    func toBook() -> Book {
        Book(
            id: self.id,
            title: volumeInfo.title,
            authors: volumeInfo.authors,
            imageURL: volumeInfo.imageLinks?.secureThumbnailURL?.absoluteString,
            service: .googleBooks
        )
    }
}

extension BookDoc {
    func toBook() -> Book {
        
        return Book(
            id: self.id,
            title: self.title,
            authors: self.author_name,
            imageURL: self.coverURL?.absoluteString,
            service: .openLibrary,
            comment: nil,
            link: self.link
        )
    }
}

