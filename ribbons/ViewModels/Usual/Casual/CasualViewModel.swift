//
//  GameViewModel.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 13/08/25.
//

import SwiftUI
import AuthenticationServices
import AVFoundation
import CloudKit

@MainActor
final class CasualViewModel: ObservableObject {
    @Published var hasAllowedPermissions = UserDefaults.standard.bool(forKey: "hasAllowedPermissions")
    @Published var hasFinishedOnBoarding = UserDefaults.standard.bool(forKey: "hasFinishedOnBoarding")
    @Published var hasAddedFriends = UserDefaults.standard.bool(forKey: "hasAddedFriends")
    @Published var wasInvitedByFriend = false
    
    init() {
        print("CasualViewModel init - hasAllowedPermissions: \(hasAllowedPermissions)")
        print("CasualViewModel init - hasFinishedOnBoarding: \(hasFinishedOnBoarding)")
        print("CasualViewModel init - hasAddedFriends: \(hasAddedFriends)")
    }

    
    func allowPermissions() {
        hasAllowedPermissions = true
        UserDefaults.standard.set(true, forKey: "hasAllowedPermissions")
    }
    
    func resetPermissions() {
        hasAllowedPermissions = false
        UserDefaults.standard.set(false, forKey: "hasAllowedPermissions")
        
        hasFinishedOnBoarding = false
        UserDefaults.standard.set(false, forKey: "hasFinishedOnBoarding")
        
        hasAddedFriends = false
        UserDefaults.standard.set(false, forKey: "hasAddedFriends")
    }

    func finishOnboarding() {
        if !UserDefaults.standard.bool(forKey: "hasFinishedOnBoarding") {
            hasFinishedOnBoarding = true
            UserDefaults.standard.set(true, forKey: "hasFinishedOnBoarding")
        }
    }
    
    func completeAddFriends() {
        hasAddedFriends = true
        UserDefaults.standard.set(true, forKey: "hasAddedFriends")
    }
    
    func inviteByFriend() {
        wasInvitedByFriend = true
    }
}
