//
//  ContractSignedView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 06/09/25.
//

import SwiftUI

struct ContractSignedView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var casualViewModel: CasualViewModel
    @EnvironmentObject var interestService: InterestService
    @EnvironmentObject var userRepo: UserRepository
    @State private var shouldNavigate = false
    
    var body: some View {
        
        NavigationStack {
            ZStack {
                Image(.backgroundStandard)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                
                withAnimation(.spring()) {
                    
                    Text("Contract Signed!")
                        .font(.rowdies(34, weight: .bold))
                        .foregroundColor(.primaryText)
                        .multilineTextAlignment(.center)
                        
                    
                }
            }
            
        }
        .onAppear {
            
            DispatchQueue.main.asyncAfter(deadline: .now()+2) {
                shouldNavigate = true
            }
            
        }
        .navigationDestination(isPresented: $shouldNavigate) {
            ExploreView()
                .transition(.blurReplace())
                .navigationBarBackButtonHidden()
        }
        .navigationBarBackButtonHidden()
        
    }
}



#Preview {
    ContractSignedView()
}
