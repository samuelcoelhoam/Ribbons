//
//  CachedMatch.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 22/10/25.
//

import Foundation
import Foundation
import SwiftData

@Model
class CachedMatch {
    @Attribute(.unique) var id: String
    var userIDs: [String]
    var interestIDs: [String]
    var createdAt: Date
    
    init(id: String, userIDs: [String], interestIDs: [String], createdAt: Date) {
        self.id = id
        self.userIDs = userIDs
        self.interestIDs = interestIDs
        self.createdAt = createdAt
    }
}
