//
//  VideoModels.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 14/08/25.
//

import Foundation

struct Video: Codable, Identifiable {
    var id = UUID()
    let title: String?
    let channel: Channel?
    let thumbnail: String?
    let description: String?
}

struct Channel: Codable, Identifiable {
    var id = UUID()
    let name: String?
    let icon: String?
}
