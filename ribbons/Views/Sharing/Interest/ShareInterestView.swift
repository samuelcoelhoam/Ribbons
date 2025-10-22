//
//  ShareInterestView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 17/10/25.
//

import SwiftUI

struct ShareInterestView: View {
    @EnvironmentObject var userRepository: UserRepository
    var interest: (MediaItem?)

    @State var showStars = true
    @State var showPlays = true
    
    @StateObject private var viewModel = ShareInterestViewModel()
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack{
            VStack {
                HStack {
                    BackButton()
                        .padding(.leading, 10)
                    Spacer()
                }
                .zIndex(1)
                .padding(5)
                
                VStack(spacing: 20) {
                    
                    // MARK: - Share View
                    ZStack {
                        InterestShareStyle(interest: interest, showStars: $showStars, showPlays: $showPlays)
                    }
                    
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(.ourWhite.opacity(0.4))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(.ourWhite, lineWidth: 1)
                    )
                    .frame(maxWidth: .infinity, maxHeight: 550)
                    
                    // MARK: - Toggle Buttons
                    HStack(spacing: 15) {
//                        Button { showPlays.toggle() } label: {
//                            CircleIcon(image: Image(systemName: "play.fill"), size: 14)
//                                .foregroundStyle(.secondaryText.opacity(0.8))
//                        }
                        Button { showStars.toggle() } label: {
                            CircleIcon(image: Image(systemName: "star.fill"))
                                .foregroundStyle(.secondaryText.opacity(0.8))
                                .font(.archivo(12, weight: .regular))
                        }
                    }
                    
                    // MARK: - Share Button
                    Button {
                        if let interest = interest {
                            viewModel.renderImage(
                                interest: interest,
                                showStars: $showStars,
                                showPlays: $showPlays,
                                userRepository: userRepository
                            )
                        }
                    } label: {
                        HStack(alignment: .lastTextBaseline) {
                            Image(systemName: "square.and.arrow.up")
                                .font(.archivo(16, weight: .bold))
                                .baselineOffset(0)
                            
                            Text("Share")
                                .font(.archivo(16, weight: .bold))
                        }
                        .foregroundStyle(.newWhite)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(
                            Capsule()
                                .fill(Color.accent.opacity(0.8))
                        )
                    }
                }
                .padding(.horizontal, 40)
            }
        }
        .navigationBarBackButtonHidden()
        .background(
            Image(.backgroundMatch)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
        )
        // MARK: - ShareSheet Automático
        .sheet(isPresented: $viewModel.showShareSheet) {
            if let image = viewModel.shareableImage {
                ShareSheet(items: [image])
            }
        }
    }
}

#Preview {
    ShareInterestView()
}
