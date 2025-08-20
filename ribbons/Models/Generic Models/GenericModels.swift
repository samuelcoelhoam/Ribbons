// // GenericModels.swift
// ribbons
//
// Created by Jessica Rodrigues on 14/08/25.


import Foundation

enum Service: String, Codable {
    case appleMusic = "Apple Music"
    case spotify = "Spotify"
    case hardcover = "Hardcover"
    case steam = "Steam"
    case youtube = "Youtube"
    case googleBooks = "Google Books"
}


protocol MediaItem {
    var id: String { get }
    var displayName: String? { get }
    var author: [String]? { get }
    var imageURL: String? { get }
    var service: Service? { get }
    var date: Date { get }
}

extension Book: MediaItem {
    var displayName: String? { title ?? "Unknown" }
    var author: [String]? { authors ?? ["Unknown"] }
    var date: Date {Date.init()}
}


extension ArtistData: MediaItem {
    var displayName: String? { name }
    var author: [String]? { [genre ?? "Unknown"] }
    var imageURL: String? { imageUrl }
    var date: Date {Date.init()}
}


extension AlbumData: MediaItem {
    var displayName: String? { name }
    var author: [String]? { [artist ?? "Unknown"] }
    var imageURL: String? { imageUrl }
    var date: Date {Date.init()}
}

extension TrackData: MediaItem {
    var displayName: String? { name }
    var author: [String]? { [artist ?? "Unknown"] }
    var imageURL: String? { imageUrl }
    var date: Date {Date.init()}
}


extension Video: MediaItem {    
    var displayName: String? { title ?? "Unknown" }
    var author: [String]? { [channel?.name ?? "Unknown"] }
    var imageURL: String? { thumbnail }
    var date: Date {Date.init()}
}

extension Channel: MediaItem {
    var displayName: String? {name ?? "Unknown" }
    var author: [String]? { ["Unknown"] }
    var imageURL: String? { icon }
    var date: Date {Date.init()}
}
