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
        case .spotify, .googleBooks, .openLibrary, .unknown: return "??"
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
        switch self {
        case .book: "Books"
        case .album: "Album"
        case .artist: "Artist"
        case .track: "Tracks"
        case .video: "Videos"
        case .channel: "Channels"
        case .game: "Games"
        }
    }
    
    var action: String {
        switch self {
        case .book: "read"
        case .album: "listened"
        case .artist: "listened"
        case .track: "listened"
        case .video: "watched"
        case .channel: "watched"
        case .game: "played"
        }
    }
    
    var attribuition: String {
        switch self {
        case .artist, .album, .track: return "results powered by Apple Music"
        case .book: return "results powered by OpenLibrary"
        case .game: return "results powered by IGDB"
        case .channel, .video: return "results powered by Youtube"
        }
    }
    
    var emptyTitle: String {
        switch self {
        case .book: "No books found"
        case .album: "No albums found"
        case .artist: "No artists found"
        case .track: "No tracks found"
        case .video: "No videos found"
        case .channel: "No channels found"
        case .game: "No games found"
        }
    }
    
    var emptyIcon: String {
        switch self {
        case .book: "book"
        case .album: "music.note.list"
        case .artist: "person.crop.square"
        case .track: "music.note"
        case .video: "play.rectangle"
        case .channel: "tv"
        case .game: "gamecontroller"
        }
    }
    
    var emptyDescription: String {
        switch self {
        case .book: "Discover new books to read."
        case .album: "Find albums to listen to."
        case .artist: "Explore artists you may like."
        case .track: "Search for tracks to enjoy."
        case .video: "Watch videos and explore new content."
        case .channel: "Follow channels you’re interested in."
        case .game: "Find new games to play."
        }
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

