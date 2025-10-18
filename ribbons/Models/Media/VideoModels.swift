//
//  VideoModels.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 14/08/25.
//

import Foundation

struct Video: Codable, Identifiable {
    let id: String
    let title: String?
    let channel: Channel?
    let thumbnail: String?
    let description: String?
    var service: Service?
    var comment: String?
    var link: String? {
        "https://www.youtube.com/watch?v=\(id)"
    }
}

struct Channel: Codable, Identifiable {
    let id: String
    let name: String?
    let icon: String?
    var service: Service?
    var comment: String?
    var link: String? {
        "https://www.youtube.com/channel/\(id)"
    }
}
