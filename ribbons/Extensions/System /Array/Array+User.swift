//
//  Array+User.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 19/09/25.
//

import Foundation

extension Array where Element == User {
    func friend(of currentUser: User) -> User? {
        return first { $0.recordID != currentUser.recordID }
    }
     
    func user(of currentUser: User) -> User? {
        return first { $0.recordID == currentUser.recordID }
    }
}


extension Array where Element == any MediaItem {
    func userInterest(of currentUser: User) -> (any MediaItem)? {
        return first { $0.owner?.userId == currentUser.userId }
    }
    
    func friendInterest(of currentUser: User) -> (any MediaItem)? {
        return first { $0.owner?.userId != currentUser.userId }
    }
}
