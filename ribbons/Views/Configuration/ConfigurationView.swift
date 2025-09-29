//
//  ConfigurationView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 13/09/25.
//

import SwiftUI
import WebKit

struct ConfigurationView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var casualViewModel: CasualViewModel
    
    @StateObject var configurationViewModel = ConfigurationViewModel()
    @ObservedObject var userRepository = UserRepository.shared
    
    @State private var showDeleteOptions = false
    @State private var showLogoutAlert = false
    @State private var deleteError = false
    @State private var showFinalDeleteAlert: DeleteOption? = nil
    
    enum DeleteOption: Identifiable {
        case data
        case account
        var id: Int { hashValue }
    }
    
    var services: [Service] = [.appleMusic, .steam, .hardcover, .youtube]
    
    var body: some View {
        NavigationStack {
            ZStack {
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        
                        ZStack(alignment: .leading) {
                            BackButton()
                            
                            HStack(alignment: .center) {
                                Spacer()
                                
                                Text("Settings")
                                    .font(.archivo(17, weight: .semiBold))
                                    .foregroundColor(.secondary)
                                
                                Spacer()
                                
                            }
                        }
                        .padding(.top, -10)
                        .padding(.bottom, 15)
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel("Settings navigation")
                        .accessibilityHint("Double tap to go back")
                        
                        
                        // MARK: Platforms
                        Text("Platforms")
                            .font(.archivo(18, weight: .semiBold))
                            .foregroundStyle(.titleText)
                            .accessibilityAddTraits(.isHeader)
                            .accessibilityLabel("Connected platforms section")
                        
                        VStack(alignment: .leading, spacing: 12) {
                            
                            VStack(spacing: 0) {
                                ForEach(services, id: \.self) { service in
                                    HStack {
                                        Image(service.iconName)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 25, height: 25)
                                            .accessibilityHidden(true)
                                        
                                        Text(service.displayName)
                                            .foregroundStyle(.secondaryText)
                                            .font(.archivo(16, weight: .regular))
                                        
                                        Spacer()
                                        
                                        if service.isConnected {
                                            ServiceButton(title: "Disconnect", isActive: true) {
                                                configurationViewModel.handleDisconnect(service: service)
                                            }
                                            .accessibilityLabel("Disconnect \(service.displayName)")
                                            .accessibilityHint("Double tap to disconnect from \(service.displayName)")
                                        } else {
                                            ServiceButton(title: "Connect", isActive: false) {
                                                configurationViewModel.showConnectionScreen = service
                                            }
                                            .accessibilityLabel("Connect \(service.displayName)")
                                            .accessibilityHint("Double tap to connect \(service.displayName)")
                                        }
                                    }
                                    .padding(.vertical, 10)
                                    .accessibilityElement(children: .combine)
                                    .accessibilityLabel("\(service.displayName), \(service.isConnected ? "connected" : "not connected")")
                                }
                            }
                        }
                        .padding()
                        .background(.thinMaterial)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.white, lineWidth: 1)
                        )
                        .cornerRadius(16)
                        .accessibilityElement(children: .contain)
                        .accessibilityLabel("Platforms settings")
                        
                        
                        // MARK: About
                        Text("About")
                            .font(.archivo(18, weight: .semiBold))
                            .foregroundStyle(.titleText)
                            .accessibilityAddTraits(.isHeader)
                            .accessibilityLabel("About section")
                        
                        VStack(alignment: .leading, spacing: 12) {
                            
                            VStack(spacing: 0) {
                                Button(action: {
                                    openLink("https://ribbons.team/terms-of-use")
                                }) {
                                    HStack {
                                        Image(systemName: "info.circle")
                                            .frame(width: 22)
                                            .accessibilityHidden(true)
                                        
                                        Text(" Terms of use")
                                            .font(.archivo(16, weight: .regular))
                                        
                                        Spacer()
                                    }
                                    .foregroundStyle(.secondaryText)
                                }
                                .padding(.vertical, 10)
                                .accessibilityLabel("Terms of use")
                                .accessibilityHint("Double tap to view terms of use")
                                
                                
                                Button(action: {
                                    openLink("https://ribbons.team/politica-de-privacidade/")
                                }) {
                                    HStack {
                                        Image(systemName: "lock")
                                            .frame(width: 22)
                                            .accessibilityHidden(true)
                                        
                                        Text(" Privacy")
                                            .font(.archivo(16, weight: .regular))
                                        
                                        Spacer()
                                    }
                                    .foregroundStyle(.secondaryText)
                                }
                                .padding(.vertical, 10)
                                .accessibilityLabel("Privacy policy")
                                .accessibilityHint("Double tap to view privacy policy")
                                
                                Button(action: {
                                    sendEmail(to: "support@ribbons.team")
                                }) {
                                    HStack {
                                        Image(systemName: "exclamationmark.triangle")
                                            .frame(width: 22)
                                            .accessibilityHidden(true)
                                        
                                        Text(" Support")
                                            .font(.archivo(16, weight: .regular))
                                        
                                        Spacer()
                                    }
                                    .foregroundStyle(.secondaryText)
                                }
                                .padding(.vertical, 10)
                                .accessibilityLabel("Support")
                                .accessibilityHint("Double tap to contact support")
                            }
                            
                        }
                        .padding()
                        .background(.thinMaterial)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.white, lineWidth: 1)
                        )
                        .cornerRadius(16)
                        .accessibilityElement(children: .contain)
                        .accessibilityLabel("About and support options")
                        
                        
                        // MARK: Account
                        Text("Account")
                            .font(.archivo(18, weight: .semiBold))
                            .foregroundStyle(.titleText)
                            .accessibilityAddTraits(.isHeader)
                            .accessibilityLabel("Account section")
                        
                        VStack(spacing: 12) {
                            Button(action: {
                                showLogoutAlert = true
                            }) {
                                HStack {
                                    Image(systemName: "rectangle.portrait.and.arrow.right")
                                        .frame(width: 22)
                                        .accessibilityHidden(true)
                                    
                                    Text(" Logout")
                                        .font(.archivo(16, weight: .regular))
                                    
                                    Spacer()
                                }
                            }
                            .foregroundStyle(.secondaryText)
                            .padding(.vertical, 10)
                            .accessibilityLabel("Logout")
                            .accessibilityHint("Double tap to log out of your account")
                            
                            Button(action: {
                                showDeleteOptions = true
                            }) {
                                HStack {
                                    Image(systemName: "trash")
                                        .frame(width: 22)
                                        .accessibilityHidden(true)
                                    
                                    Text(" Delete Account / Data")
                                        .font(.archivo(16, weight: .regular))
                                    
                                    Spacer()
                                }
                            }
                            .foregroundStyle(.red)
                            .padding(.vertical, 10)
                            .accessibilityLabel("Delete account or data")
                            .accessibilityHint("Double tap to delete your account or data")
                        }
                        
                        .padding()
                        .background(.thinMaterial)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.white, lineWidth: 1)
                        )
                        .cornerRadius(16)
                        .accessibilityElement(children: .contain)
                        .accessibilityLabel("Account management options")
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 20)
                    .padding(.top, 60)
                    .padding(.bottom)
                }
                .accessibilityElement(children: .contain)
                .accessibilityLabel("Settings screen")
                
                
                if configurationViewModel.isDeleting {
                    ZStack {
                        Color.black.opacity(0.4).ignoresSafeArea()
                        VStack(spacing: 12) {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .accessibilityLabel("Processing")
                            Text("Deleting…")
                                .foregroundColor(.white)
                                .font(.archivo(16, weight: .medium))
                        }
                        .padding(24)
                        .background(Color.black.opacity(0.7))
                        .cornerRadius(16)
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel("Deleting, please wait")
                    }
                    .transition(.opacity)
                    .zIndex(1)
                }
            }
            .background(
                Image(.backgroundStandard)
                    .ignoresSafeArea()
                    .scaledToFill()
                    .accessibilityHidden(true)
            )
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
            .alert("There was an error while deleting you data/account. Try Again!", isPresented: $deleteError) {
                Button("OK", role: .cancel) { }
                .accessibilityLabel("OK")
            }
            .accessibilityLabel("Deletion error")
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
                                .sheet(item: $configurationViewModel.showConnectionScreen) { service in
                                    ConnectionView(service: service)
                                }
                                .sheet(isPresented: $configurationViewModel.showYouTubeWebView) {
                                    WebView(URL(string: "https://myaccount.google.com/permissions")!)
                                        .accessibilityLabel("YouTube permissions web view")
                                }
                                .navigationBarBackButtonHidden()
            
        }
    }
    
    // MARK: - Helpers
    private func openLink(_ urlString: String) {
        if let url = URL(string: urlString) {
            UIApplication.shared.open(url)
        }
    }
    
    private func sendEmail(to: String) {
        if let url = URL(string: "mailto:\(to)") {
            UIApplication.shared.open(url)
        }
    }
}


// MARK: - WebView
struct WebView: UIViewRepresentable {
    let url: URL
    
    init(_ url: URL) {
        self.url = url
    }
    
    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.load(URLRequest(url: url))
        return webView
    }
    
    func updateUIView(_ uiView: WKWebView, context: Context) {}
}
