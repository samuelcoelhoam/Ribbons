//
//  ProfileView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 16/09/25.
//

import SwiftUI

struct ProfileView: View {
    let user: User?
    @EnvironmentObject var userRepository: UserRepository
    @EnvironmentObject var friendRequestService: FriendRequestService
    @Environment(\.dismiss) var dismiss
    
    @StateObject var profileViewModel: ProfileViewModel
    
    

    @State var selectedSection: String = ""
    
    var isCurrentUser: Bool {
        if let id = user?.userId {
            return id == userRepository.currentUserModel?.userId
        } else {
            return false
        }
    }
    
    var sections: [String] {
        isCurrentUser ? ["My Interests", "My Matches"] : ["Interests", "Matches"]
    }
    
    var body: some View {
        if let user = user {
            
            ZStack {
                NavigationStack {
                    ScrollView {
                        VStack(spacing: 16) {
                            
                            // MARK: - Top Bar
                            HStack {
                                BackButton()
                                Spacer()
                                
                                if isCurrentUser {
                                    // Editar perfil
                                    NavigationLink {
                                        CustomizeProfileView(user: user)
                                    } label: {
                                        CircleIcon(systemName: "applepencil.gen2")
                                            .foregroundStyle(.primaryText)
                                    }
                                    
                                    // Configurações
                                    NavigationLink {
                                        ConfigurationView()
                                    } label: {
                                        CircleIcon(systemName: "gearshape.fill")
                                            .foregroundStyle(.primaryText)
                                    }
                                    
                                } else {
                                    // Botão unfriend ou bloquear
                                    Button {
                                        profileViewModel.blockFriend(user)
                                        dismiss()
                                    } label: {
                                        CircleIcon(systemName: "heart.slash")
                                            .foregroundStyle(.red)
                                    }
                                }
                            }
                            .padding(12)
                            
                            // MARK: - Header
                            VStack {
                                if let profilePic = user.profilePic {
                                    Image(uiImage: profilePic)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 150, height: 150)
                                        .clipShape(RoundedRectangle(cornerRadius: 20))
                                } else {
                                    Image(systemName: "person.crop.square.fill")
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 150, height: 150)
                                        .clipShape(RoundedRectangle(cornerRadius: 20))
                                        .foregroundStyle(.accent.opacity(0.5))
                                }
                                
                                Text(user.name ?? "...")
                                    .font(.rowdies(24, weight: .bold))
                                    .foregroundStyle(.primaryText)
                                    .bold()
                            }
                            .padding(.bottom, 8)
                            
                            // MARK: - Segment control
                            CapsuleTab(selectedSection: $selectedSection, sections: sections)
                                .padding(.horizontal)
                            
                            // MARK: - Conteúdo
                            Group {
                                switch selectedSection {
                                case sections.first:
                                    InterestView(user: user)
                                case sections.last:
                                    MatchView(user: user)
                                default:
                                    EmptyView()
                                }
                            }
                            .padding(.horizontal, 5)
                            .animation(.easeInOut, value: selectedSection)
                            .padding(.bottom, 40)
                        }
                        .padding(.top)
                    }
                    .background {
                        Image(.backgroundStandard)
                            .resizable()
                            .scaledToFill()
                            .ignoresSafeArea()
                    }
                    .refreshable {
                        selectedSection = sections.first ?? ""
                        
                        profileViewModel.configure(
                            userRepository: userRepository,
                            friendRequestService: friendRequestService
                        )
                    }
                    .navigationBarBackButtonHidden(true)
                    .navigationBarTitleDisplayMode(.inline)
                }
            }
            .onAppear {
                selectedSection = sections.first ?? ""
                
                profileViewModel.configure(
                    userRepository: userRepository,
                    friendRequestService: friendRequestService
                )
            }
            
            
        } else {
            EmptyView()
        }
    }
}

