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
    @EnvironmentObject var exploreViewModel: ExploreViewModel
    @EnvironmentObject var friendRequestService: FriendRequestService
    @Environment(\.dismiss) var dismiss
    
    @StateObject var profileViewModel: ProfileViewModel
    
    var isOwner: Bool {
        guard let currentUser = userRepository.currentUserModel else { return false }
        return user?.recordID == currentUser.recordID
    }
    
    @State var selectedSection: String = ""
    
    // Controle do diálogo
    @State private var showBlockConfirmation = false
    @State private var isBlocking = false
    @State private var showError = false
    
    var isCurrentUser: Bool {
        if let id = user?.userId {
            return id == userRepository.currentUserModel?.userId
        } else {
            return false
        }
    }
    
    var sections: [String] {
        var base = [
            NSLocalizedString("interests_section", comment: "Title for the interests section"),
            NSLocalizedString("matches_section", comment: "Title for the matches section")
        ]
        
        if isOwner {
            base.append(NSLocalizedString("friends_section", comment: "Title for the friends section"))
        }
        
        return base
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
                                    .accessibilityLabel("Back button")
                                    .accessibilityHint("Double tap to go back")
                                Spacer()
                                
                                if isCurrentUser {
                                    NavigationLink {
                                        CustomizeProfileView(user: user)
                                    } label: {
                                        CircleIcon(image: Image("edit"))
                                            .foregroundStyle(.primaryText)
                                    }
                                    .accessibilityLabel("Edit profile")
                                    .accessibilityHint("Double tap to customize your profile")
                                    
                                    NavigationLink {
                                        ConfigurationView()
                                    } label: {
                                        CircleIcon(image: Image(systemName: "gearshape.fill"))
                                            .foregroundStyle(.primaryText)
                                    }
                                    .accessibilityLabel("Settings")
                                    .accessibilityHint("Double tap to open settings")
                                    
                                } else {
                                    Button {
                                        showBlockConfirmation = true
                                    } label: {
                                        CircleIcon(image: Image(systemName: "heart.slash"))
                                            .foregroundStyle(.red)
                                    }
                                    .accessibilityLabel("Block user")
                                    .accessibilityHint("Double tap to block \(user.name ?? "this user")")
                                }
                            }
                            .padding(12)
                            .accessibilityElement(children: .contain)
                            .accessibilityLabel("Profile navigation bar")
                            
                            // MARK: - Header
                            VStack {
                                if let profilePic = user.profilePic {
                                    Image(uiImage: profilePic)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 150, height: 150)
                                        .clipShape(RoundedRectangle(cornerRadius: 20))
                                        .accessibilityLabel("\(user.name ?? "User")'s profile picture")
                                } else {
                                    Image(systemName: "person.crop.square.fill")
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 150, height: 150)
                                        .clipShape(RoundedRectangle(cornerRadius: 20))
                                        .foregroundStyle(.accent.opacity(0.5))
                                        .accessibilityLabel("Default profile picture")
                                }
                                
                                Text(user.name ?? "...")
                                    .font(.rowdies(24, weight: .bold))
                                    .foregroundStyle(.primaryText)
                                    .bold()
                                    .accessibilityAddTraits(.isHeader)
                                    .accessibilityLabel("Profile of \(user.name ?? "Unknown user")")
                            }
                            .padding(.bottom, 8)
                            .accessibilityElement(children: .combine)
                            .accessibilityLabel("Profile header section")
                            
                            // MARK: - Segment control
                            CapsuleTab(selectedSection: $selectedSection, sections: sections)
                                .padding(.horizontal)
                                .accessibilityElement(children: .contain)
                                .accessibilityLabel("Profile content sections")
                            
                            // MARK: - Conteúdo
                            Group {
                                switch selectedSection {
                                case sections[0]:
                                    InterestView(user: user)
                                        .accessibilityLabel("\(isCurrentUser ? "My Interests" : "Interests") section")

                                case sections[1]:
                                    MatchView(user: user)
                                        .accessibilityLabel("\(isCurrentUser ? "My Matches" : "Matches") section")

                                case sections.count > 2 ? sections[2] : "":
                                    FriendsView()
                                        .accessibilityLabel("\(isCurrentUser ? "My Friends" : "Friends") section")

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
                            .accessibilityHidden(true)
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
                    .accessibilityElement(children: .contain)
                    .accessibilityLabel("Profile screen")
                }
                
                // MARK: - Loading overlay
                if isBlocking {
                    Color.black.opacity(0.4)
                        .ignoresSafeArea()
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel("Blocking user overlay")
                    
                    ProgressView("Blocking user...")
                        .padding()
                        .background(RoundedRectangle(cornerRadius: 12).fill(Color.ourWhite))
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel("Blocking user, please wait")
                }
                
                ForEach(exploreViewModel.explosions) { explosion in
                        Text(explosion.emoji)
                            .font(.largeTitle)
                            .position(explosion.origin)
                            .offset(explosion.offset)
                            .opacity(explosion.opacity)
                    }
            }
            .onAppear {
                selectedSection = sections.first ?? ""
                profileViewModel.configure(
                    userRepository: userRepository,
                    friendRequestService: friendRequestService
                )
            }
            // MARK: - Alert confirmação
            .alert("Block \(user.name ?? "this user")?", isPresented: $showBlockConfirmation) {
                Button("Cancel", role: .cancel) {}
                    .accessibilityLabel("Cancel block")
                Button("Block", role: .destructive) {
                    Task {
                        await blockAndDismiss(user: user)
                    }
                }
                .accessibilityLabel("Confirm block user")
            } message: {
                Text("This will remove them from your friends and delete all chats.")
            }
            .accessibilityLabel("Block user confirmation")
            // MARK: - Erro
            .alert("Error", isPresented: $showError) {
                Button("OK", role: .cancel) {}
                    .accessibilityLabel("OK")
            } message: {
                Text("Something went wrong while blocking this user.")
            }
            .accessibilityLabel("Block user error")
            
            
        } else {
            EmptyView()
                .accessibilityLabel("User not available")
        }
    }
    
    private func blockAndDismiss(user: User) async {
        isBlocking = true
        do {
            try await profileViewModel.blockFriendAsync(user)
            isBlocking = false
            dismiss()
        } catch {
            isBlocking = false
            showError = true
        }
    }
}

