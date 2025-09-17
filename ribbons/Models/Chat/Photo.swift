//
//  Photo.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 17/09/25.
//

import UIKit

struct Photo {
    let id: String
    let image: UIImage
    let chatID: String
    let creationDate: Date
}

struct VideoMedia {
    let url: URL
    let chatID: String
    let creationDate: Date
    let duration: TimeInterval
    let thumbnail: UIImage? // útil para exibição rápida no chat
}

struct Audio {
    let id: String
    let url: URL
    let chatID: String
    let creationDate: Date
    let duration: TimeInterval
}
