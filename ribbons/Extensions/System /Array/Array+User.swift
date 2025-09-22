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
