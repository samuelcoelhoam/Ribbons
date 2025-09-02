//
//  ContentView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 05/08/25.
//

import SwiftUI
struct CasualView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var exploreViewModel: ExploreViewModel
    @EnvironmentObject var casualViewModel: CasualViewModel
    
    var body: some View {
        Group {
            if (casualViewModel.hasAllowedPermissions && casualViewModel.hasFinishedOnBoarding) {
                ExploreView()
                } else {
                PermissionsView()
                }
            }
    }
}
