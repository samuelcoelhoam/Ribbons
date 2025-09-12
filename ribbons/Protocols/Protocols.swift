//
//  Protocols.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 27/08/25.
//

import Foundation

protocol DisplayableItem {
    var imageURL: String? { get }
    var category: MediaCategory { get }
    var owner : User? { get }
    var service: Service? { get }
    var details : [String]? { get }
}
