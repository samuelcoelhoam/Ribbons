//
//  ConfigSheetsAndAlerts.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 29/09/25.
//

import SwiftUI


// MARK: - Sheets and Alerts Modifier
struct ConfigSheetsAndAlerts: ViewModifier {
    @ObservedObject var authViewModel: AuthViewModel
    @ObservedObject var casualViewModel: CasualViewModel
    @ObservedObject var configurationViewModel: ConfigurationViewModel
    @ObservedObject var userRepository: UserRepository
    
    @Binding var showLogoutAlert: Bool
    @Binding var showDeleteOptions: Bool
    @Binding var showFinalDeleteAlert: ConfigurationView.DeleteOption?
    @Binding var deleteError: Bool
    
    func body(content: Content) -> some View {
        content
            // Logout
            .alert("Logout", isPresented: $showLogoutAlert) {
                Button("Logout", role: .destructive) {
                    authViewModel.signOut()
                }
                .accessibilityLabel("Confirm logout")
                
                Button("Cancel", role: .cancel) {}
                    .accessibilityLabel("Cancel logout")
            } message: {
                Text("Are you sure you want to log out?")
            }
            .accessibilityLabel("Logout confirmation")
            
            // Disconnect service
            .alert(item: $configurationViewModel.showDisconnectAlert) { service in
                Alert(
                    title: Text("Disconnect \(service.displayName)?"),
                    message: Text("All data related to this service will be deleted. Do you want to continue?"),
                    primaryButton: .destructive(Text("Disconnect")) {
                        configurationViewModel.confirmDisconnect(service)
                    },
                    secondaryButton: .cancel()
                )
            }
            .accessibilityLabel("Disconnect service confirmation")
            
            // Delete error
            .alert("There was an error while deleting your data/account. Try Again!",
                   isPresented: $deleteError) {
                Button("OK", role: .cancel) {}
                    .accessibilityLabel("OK")
            }
            .accessibilityLabel("Deletion error")
            
            // Delete confirmation
            .alert("Delete", isPresented: Binding<Bool>(
                get: { showFinalDeleteAlert != nil },
                set: { if !$0 { showFinalDeleteAlert = nil } }
            )) {
                if let option = showFinalDeleteAlert {
                    switch option {
                    case .data:
                        Button("Delete", role: .destructive) {
                            configurationViewModel.isDeletingData = true
                            userRepository.deleteAllMyData { ok in
                                configurationViewModel.isDeletingData = false
                                if !ok { deleteError = true }
                            }
                        }
                        .accessibilityLabel("Confirm delete data")
                        Button("Cancel", role: .cancel) {}
                            .accessibilityLabel("Cancel delete data")
                        
                    case .account:
                        Button("Delete Account", role: .destructive) {
                            configurationViewModel.isDeletingAccount = true
                            userRepository.deleteAccount { success in
                                configurationViewModel.isDeletingAccount = false
                                if success {
                                    authViewModel.saveRecordStatus(status: false)
                                    casualViewModel.resetPermissions()
                                    authViewModel.signOut()
                                } else {
                                    deleteError = true
                                }
                            }
                        }
                        .accessibilityLabel("Confirm delete account")
                        Button("Cancel", role: .cancel) {}
                            .accessibilityLabel("Cancel delete account")
                    }
                }
            } message: {
                if let option = showFinalDeleteAlert {
                    switch option {
                    case .data:
                        Text("This will permanently remove all your interests and matches. Are you sure?")
                    case .account:
                        Text("This will permanently delete your account and all related data. Are you absolutely sure?")
                    }
                }
            }
            .accessibilityLabel("Delete confirmation dialog")
            
            // Steam Sheet
            .sheet(isPresented: $authViewModel.showSteamSheet) {
                SteamLinkSheet(gameViewModel: authViewModel.gameViewModel)
                    .presentationDetents([.height(UIScreen.main.bounds.height * 0.6)])
                    .presentationDragIndicator(.visible)
                    .presentationCornerRadius(25)
                    .background(.clear)
                    .presentationBackground(.clear)
            }
            
            // Hardcover Sheet
            .sheet(isPresented: $authViewModel.showHardcoverSheet) {
                HardcoverLinkSheet(bookViewModel: authViewModel.bookViewModel)
                    .presentationDetents([.height(UIScreen.main.bounds.height * 0.6)])
                    .presentationDragIndicator(.visible)
                    .presentationCornerRadius(25)
                    .background(.clear)
                    .presentationBackground(.clear)
            }
            
            // Delete options
            .confirmationDialog("Delete Options",
                                isPresented: $showDeleteOptions,
                                titleVisibility: .visible) {
                Button("Delete only my data") {
                    showFinalDeleteAlert = .data
                }
                .accessibilityLabel("Delete only my data")
                
                Button("Delete my account") {
                    showFinalDeleteAlert = .account
                }
                .accessibilityLabel("Delete my account")
                
                Button("Cancel", role: .cancel) {}
                    .accessibilityLabel("Cancel deletion")
            }
            .accessibilityLabel("Delete options selection")
            
            // Connection screen
            .sheet(item: $configurationViewModel.showConnectionScreen) { service in
                ConnectionView(service: service)
            }
            
            // YouTube web view
            .sheet(isPresented: $configurationViewModel.showYouTubeWebView) {
                WebView(URL(string: "https://myaccount.google.com/permissions")!)
                    .accessibilityLabel("YouTube permissions web view")
            }
    }
}
