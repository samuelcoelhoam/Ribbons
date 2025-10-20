//
//  ChatListView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 11/09/25.
//

import SwiftUI
import CloudKit

struct ChatListView: View {
    
    @EnvironmentObject private var vm: ChatListViewModel
    @EnvironmentObject var exploreViewModel: ExploreViewModel
    @EnvironmentObject var userRepository: UserRepository
    @FocusState private var isSearchFieldFocused: Bool
    
    var body: some View {
        NavigationStack {
            ZStack {
                VStack {
                    HStack {
                        if vm.isSearching {
                            // Search field expandido
                            HStack {
                                Image(systemName: "magnifyingglass")
                                    .foregroundColor(.secondaryText)
                                
                                TextField("Search chats...", text: $vm.searchText)
                                    .foregroundColor(.primaryText)
                                    .submitLabel(.search)
                                    .focused($isSearchFieldFocused)
                                    .onAppear {
                                                    DispatchQueue.main.async {
                                                        isSearchFieldFocused = true
                                                    }
                                                }
                                
                                if !vm.searchText.isEmpty {
                                    Button(action: {
                                        vm.searchText = ""
                                    }) {
                                        Image(systemName: "xmark.circle.fill")
                                            .foregroundColor(.secondaryText)
                                    }
                                }
                            }
                            .padding(10)
                            .background(.thickMaterial)
                            .cornerRadius(12)
                            .transition(.scale.combined(with: .opacity))
                            
                            
                        } else {
                            // Botão de search normal
                            Button(action: {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                    vm.isSearching = true
                                }
                            }) {
                                Image(systemName: "magnifyingglass")
                                    .font(.system(size: 19, weight: .semibold))
                                    .foregroundColor(.secondaryText)
                                    .padding(12)
                                    .background(Circle().fill(.thickMaterial))
                            }
                            
                            Spacer()
                            
                            Text("Chat")
                                .font(.archivo(17, weight: .semiBold))
                                .foregroundStyle(.terciaryText)
                            
                            Spacer()
                            
                            NavigationLink {
                                AddFriendsView()
                            } label: {
                                Image("add_friend")
                                    .renderingMode(.template)
                                    .font(.system(size: 24, weight: .semibold))
                                    .foregroundColor(.secondaryText)
                                    .padding(10)
                                    .background(Circle().fill(.thickMaterial))
//                                CircleIcon(image: Image("add_friend").renderingMode(.template))
//                                    .font(.system(size: 24, weight: .semibold))
//                                    .foregroundStyle(.secondaryText)
//                                    .background(Circle().fill(.thickMaterial))
                            }
                            
                        }
                    }
                    .padding(.top, 18)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 34)
                    
                    if !vm.isSearching {
                        
                        HStack  {
                            ForEach(ChatListViewModel.ChatFilter.allCases, id: \.self) { filter in
                                Button(action: {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        vm.selectedFilter = filter
                                    }
                                }) {
                                    Text(filter.label)
                                        .font(.archivo(16, weight: .medium))
                                        .foregroundStyle(vm.selectedFilter == filter ? Color.ourWhite : Color.gray.opacity(0.9))
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 8)
                                        .background(
                                            Capsule()
                                                .fill(vm.selectedFilter == filter ? Color.primaryText : Color.ourWhite.opacity(0.3))
                                        )
                                        .overlay(
                                            Capsule().stroke(vm.selectedFilter == filter ? Color.clear : Color.ourWhite, lineWidth: 1)
                                        )
                                }
                            }
                            Spacer()
                        }
                        .padding(.horizontal, 24)
                        .padding(.bottom, vm.filteredChats.isEmpty ? 0 : 32)
                    }
                    
                    if vm.filteredChats.isEmpty {
                        ContentUnavailableView(
                            vm.selectedFilter == .unread ? "No unread messages." : "No chats yet.",
                            systemImage: vm.selectedFilter == .unread ? "checkmark.circle" : "bubble.left.and.bubble.right",
                            description: Text(vm.selectedFilter == .unread ?
                                              "You're all caught up!" :
                                                "Start a conversation with your friends!"
                                             )
                        )
                        .foregroundColor(.secondaryText)
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 0) {
                                ForEach(vm.filteredChats, id: \.id) { chat in
                                    NavigationLink {
                                        ChatView(chat: chat)
                                            .environmentObject(exploreViewModel)
                                    } label: {
                                        ChatRow(chat: chat)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            .background(Color.clear
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                            )
                                            .frame(maxWidth: .infinity, alignment: .leading)

                                    }
                                    .buttonStyle(PlainButtonStyle())
                                    .padding(.horizontal, 20)
                                    .padding(.bottom, 30)
                                }
                            }
                        }
                    }
                }
            }
            .onTapGesture {
                if vm.isSearching {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        vm.isSearching = false
                        vm.searchText = ""
                        // Esconder teclado
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    }
                }
            }
            .background(
                Image(.backgroundStandard)
                    .resizable()
                    .ignoresSafeArea()
                    .scaledToFill()
                    .onTapGesture {
                        if vm.isSearching {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                vm.isSearching = false
                                vm.searchText = ""
//                                // Esconder teclado
//                                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                            }
                        }
                    }
            )
            .onAppear {
                userRepository.refreshFriends()
                if vm.chats.isEmpty {
                    Task { await vm.load() }
                }
            }
        }
    }
}
