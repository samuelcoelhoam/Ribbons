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
                        
                        
                        // MARK: Platforms
                        Text("Platforms")
                            .font(.archivo(18, weight: .semiBold))
                            .foregroundStyle(.titleText)
                        
                        VStack(alignment: .leading, spacing: 12) {
                            
                            VStack(spacing: 0) {
                                ForEach(services, id: \.self) { service in
                                    HStack {
                                        Image(service.iconName)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 25, height: 25)
                                        
                                        Text(service.displayName)
                                            .foregroundStyle(.secondaryText)
                                            .font(.archivo(16, weight: .regular))
                                        
                                        Spacer()
                                        
                                        if service.isConnected {
                                            ServiceButton(title: "Disconnect", isActive: true) {
                                                configurationViewModel.handleDisconnect(service: service)
                                            }
                                        } else {
                                            ServiceButton(title: "Connect", isActive: false) {
                                                configurationViewModel.showConnectionScreen = service
                                            }
                                        }
                                    }
                                    .padding(.vertical, 10)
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
                        
                        
                        // MARK: About
                        Text("About")
                            .font(.archivo(18, weight: .semiBold))
                            .foregroundStyle(.titleText)
                        
                        VStack(alignment: .leading, spacing: 12) {
                            
                            VStack(spacing: 0) {
                                Button(action: {
                                    openLink("https://ribbons.team/terms-of-use")
                                }) {
                                    HStack {
                                        Image(systemName: "info.circle")
                                            .frame(width: 22)
                                        
                                        Text(" Terms of use")
                                            .font(.archivo(16, weight: .regular))
                                        
                                        Spacer()
                                    }
                                    .foregroundStyle(.secondaryText)
                                }
                                .padding(.vertical, 10)
                                
                                
                                Button(action: {
                                    openLink("https://ribbons.team/politica-de-privacidade/")
                                }) {
                                    HStack {
                                        Image(systemName: "lock")
                                            .frame(width: 22)
                                        
                                        Text(" Privacy")
                                            .font(.archivo(16, weight: .regular))
                                        
                                        Spacer()
                                    }
                                    .foregroundStyle(.secondaryText)
                                }
                                .padding(.vertical, 10)
                                
                                Button(action: {
                                    sendEmail(to: "support@ribbons.team")
                                }) {
                                    HStack {
                                        Image(systemName: "exclamationmark.triangle")
                                            .frame(width: 22)
                                        
                                        Text(" Support")
                                            .font(.archivo(16, weight: .regular))
                                        
                                        Spacer()
                                    }
                                    .foregroundStyle(.secondaryText)
                                }
                                .padding(.vertical, 10)
                            }
                            
                        }
                        .padding()
                        .background(.thinMaterial)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.white, lineWidth: 1)
                        )
                        .cornerRadius(16)
                        
                        
                        // MARK: Account
                        Text("Account")
                            .font(.archivo(18, weight: .semiBold))
                            .foregroundStyle(.titleText)
                        
                        VStack(spacing: 12) {
                            Button(action: {
                                showLogoutAlert = true
                            }) {
                                HStack {
                                    Image(systemName: "rectangle.portrait.and.arrow.right")
                                        .frame(width: 22)
                                    
                                    Text(" Logout")
                                        .font(.archivo(16, weight: .regular))
                                    
                                    Spacer()
                                }
                            }
                            .foregroundStyle(.secondaryText)
                            .padding(.vertical, 10)
                            
                            Button(action: {
                                showDeleteOptions = true
                            }) {
                                HStack {
                                    Image(systemName: "trash")
                                        .frame(width: 22)
                                    
                                    Text(" Delete Account / Data")
                                        .font(.archivo(16, weight: .regular))
                                    
                                    Spacer()
                                }
                            }
                            .foregroundStyle(.red)
                            .padding(.vertical, 10)
                        }
                        
                        .padding()
                        .background(.thinMaterial)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.white, lineWidth: 1)
                        )
                        .cornerRadius(16)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 20)
                    .padding(.top, 60)
                    .padding(.bottom)
                }
                
                
                if configurationViewModel.isDeleting {
                    ZStack {
                        Color.black.opacity(0.4).ignoresSafeArea()
                        VStack(spacing: 12) {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            Text("Deleting…")
                                .foregroundColor(.white)
                                .font(.archivo(16, weight: .medium))
                        }
                        .padding(24)
                        .background(Color.black.opacity(0.7))
                        .cornerRadius(16)
                    }
                    .transition(.opacity)
                    .zIndex(1)
                }
            }
            .background(
                Image(.backgroundStandard)
                    .ignoresSafeArea()
                    .scaledToFill()
            )
            .alert("Logout", isPresented: $showLogoutAlert) {
                Button("Logout", role: .destructive) {
                    authViewModel.signOut()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Are you sure you want to log out?")
            }
            .alert(item: $configurationViewModel.showDisconnectAlert) { service in
                Alert(
                    title: Text("Desconectar \(service.displayName)?"),
                    message: Text("Todos os dados relacionados a este serviço serão apagados. Deseja continuar?"),
                    primaryButton: .destructive(Text("Desconectar")) {
                        configurationViewModel.confirmDisconnect(service)
                    },
                    secondaryButton: .cancel()
                )
            }
            .alert("There was an error while deleting you data/account. Try Again!", isPresented: $deleteError) {
                Button("OK", role: .cancel) { }
            }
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
                        Button("Cancel", role: .cancel) {}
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
                        Button("Cancel", role: .cancel) {}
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
            .confirmationDialog("Delete Options",
                                isPresented: $showDeleteOptions,
                                titleVisibility: .visible) {
                Button("Delete only my data") {
                    showFinalDeleteAlert = .data
                }
                Button("Delete my account") {
                    showFinalDeleteAlert = .account
                }
                Button("Cancel", role: .cancel) {}
            }
                                .sheet(item: $configurationViewModel.showConnectionScreen) { service in
                                    ConnectionView(service: service)
                                }
                                .sheet(isPresented: $configurationViewModel.showYouTubeWebView) {
                                    WebView(URL(string: "https://myaccount.google.com/permissions")!)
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
