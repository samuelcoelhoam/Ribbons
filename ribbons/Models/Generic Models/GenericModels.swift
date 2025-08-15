// // GenericModels.swift
// ribbons
//
// Created by Jessica Rodrigues on 14/08/25.


import Foundation
protocol MediaItem {
    var id: String { get }
    var displayName: String? { get }
    var author: [String]? { get }
    var imageURL: String? { get }
}

extension Book: MediaItem {
    var displayName: String? { title ?? "Unknown" }
    var author: [String]? { authors ?? ["Unknown"] }
}


extension ArtistData: MediaItem {
    var displayName: String? { name }
    var author: [String]? { [genre ?? "Unknown"] }
    var imageURL: String? { imageUrl }
}


extension AlbumData: MediaItem {
    var displayName: String? { name }
    var author: [String]? { [artist ?? "Unknown"] }
    var imageURL: String? { imageUrl }
}


extension Video: MediaItem {    
    var displayName: String? { title ?? "Unknown" }
    var author: [String]? { [channel?.name ?? "Unknown"] }
    var imageURL: String? { thumbnail }
}

extension Channel: MediaItem {
    var displayName: String? {name ?? "Unknown" }
    var author: [String]? { ["Unknown"] }
    var imageURL: String? { icon }
}
