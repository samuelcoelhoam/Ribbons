//
//  SuccessfulConnectionView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 20/08/25.
//

import SwiftUI

struct SuccessfulConnectionView: View {
    @ObservedObject var exploreViewModel: ExploreViewModel
    
    var body: some View {
        ZStack {
            Image(.backgroundStandard)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            Text("Apps connected successfull!")
                .font(.rowdies(34, weight: .bold))
                .foregroundColor(.primaryText)
                .multilineTextAlignment(.center)
        }.onAppear {
            Task {
                await exploreViewModel.fetchAllAPIsInformations()
            }
        }
        .onAppear {
            Task {
                await exploreViewModel.saveAPIsInformations()
            }
            
        }
    }
}

