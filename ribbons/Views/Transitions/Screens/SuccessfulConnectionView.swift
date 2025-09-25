//
//  SuccessfulConnectionView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 20/08/25.
//

import SwiftUI

struct SuccessfulConnectionView: View {
    @EnvironmentObject var casualViewModel: CasualViewModel
    @EnvironmentObject var backgroundService: BackgroundSyncService

    var body: some View {
        NavigationStack {
            ZStack {
                Image(.backgroundStandard)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                
                Text("Apps connected successfully!")
                    .font(.rowdies(34, weight: .bold))
                    .foregroundColor(.primaryText)
                    .multilineTextAlignment(.center)
            }
            .onAppear {
                casualViewModel.allowPermissions()
                casualViewModel.finishOnboarding() // ← ADICIONE ESTA LINHA
                Task {
                    await backgroundService.addFromAPIS()
                }
            }
        }
    }
}
