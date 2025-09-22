//
//  MatchChatContext.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 22/09/25.
//


import Foundation
import SwiftUI

class MatchChatContext: ObservableObject {
    @Published var currentMatch: Match?
    @Published var isMatchChat: Bool = false
    
    func setMatch(_ match: Match?) {
        currentMatch = match
        isMatchChat = match != nil
    }
    
    func clearMatch() {
        currentMatch = nil
        isMatchChat = false
    }
}