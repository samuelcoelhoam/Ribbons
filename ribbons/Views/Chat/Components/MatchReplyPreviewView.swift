//
//  MatchReplyPreviewView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 22/09/25.
//

import SwiftUI

struct MatchReplyPreviewView: View {
    let match: Match
    let isOwner: Bool
    let onCancel: () -> Void
    
    @State private var currentUser: User? = nil
    @State private var otherUser: User? = nil
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            
            // Título lateral + Card
            HStack(alignment: .center, spacing: 8) {
                
                if !isOwner {
                    VStack {
                        Capsule()
                            .fill(Color.accentColor)
                            .frame(width: 4, height: 152)
                    }
                }
                // Barra + Texto "Match"
                ZStack (alignment: .topLeading){
                    VStack (alignment: isOwner ? .trailing : .leading) {
                        
                        HStack {
                            Text("Match")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.accent)
                                .padding(.leading, 4)
                            
                        }
                        HStack(spacing: 12) {
                            
                            VStack () {
                                if let profile = currentUser?.profilePic {
                                    Image(uiImage: profile)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 48, height: 48)
                                        .clipShape(Circle())
                                } else {
                                    Image(systemName: "person.circle.fill")
                                        .resizable()
                                        .frame(width: 48, height: 48)
                                }
                                
                                Text(currentUser?.name ?? "Você")
                                    .font(.archivo(14, weight: .medium))
                                    .lineLimit(1)
                            }
                            
                            
                            VStack(spacing: 8) {
                                if let item = match.interests.first {
                                    GeometryReader { geometry in
                                        CoverView(size: 200, item: item)
                                            .position(x: geometry.size.width/2, y: geometry.size.height/2)
                                            .scaleEffect(geometry.size.height / 210)
                                    }
                                    .frame(width: 48, height: 48)
                                    
                                    Text(match.interests.first?.displayName ?? "Unknown")
                                        .font(.archivo(14, weight: .semiBold))
                                        .multilineTextAlignment(.center)
                                        .foregroundStyle(.accent)
                                        .lineLimit(2)
                                        .frame(width: 100)
                                }
                            }
                            
                            VStack {
                                if let profile = otherUser?.profilePic {
                                    Image(uiImage: profile)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 48, height: 48)
                                        .clipShape(Circle())
                                } else {
                                    Image(systemName: "person.circle.fill")
                                        .resizable()
                                        .frame(width: 48, height: 48)
                                }
                                
                                Text(otherUser?.name ?? "Amigo")
                                    .font(.archivo(14, weight: .medium))
                                    .lineLimit(1)
                                    .fixedSize()
                            }
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(.ultraThinMaterial)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(Color.ourWhite, lineWidth: 1)
                                        .padding(.horizontal, 1)
                                )
                        )
                        
                        
                    }
                }
                if isOwner {
                    VStack {
                        Capsule()
                            .fill(Color.accentColor)
                            .frame(width: 4, height: 152)
                    }
                }
            }
            
        }
        .onAppear(perform: setupUsers)
    }
    
    // MARK: - Identificar quem é o usuário atual e o outro
    private func setupUsers() {
        guard let currentUserModel = UserRepository.shared.currentUserModel else {
            self.currentUser = match.users.first
            self.otherUser = match.users.last
            return
        }
        
        if let userMatch = match.users.first(where: { $0.recordID == currentUserModel.recordID }) {
            // O usuário atual está entre os usuários do match
            self.currentUser = userMatch
            self.otherUser = match.users.first(where: { $0.recordID != currentUserModel.recordID })
        } else {
            // fallback – caso o currentUserModel ainda não tenha sido carregado
            self.currentUser = match.users.first
            self.otherUser = match.users.last
        }
    }
}
