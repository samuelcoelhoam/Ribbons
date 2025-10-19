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
                                            ServiceButton(title:  NSLocalizedString("disconnect_button", comment: "Disconnect service"), isActive: true) {
                                                configurationViewModel.handleDisconnect(service: service)
                                            }
                                            .accessibilityLabel("Disconnect \(service.displayName)")
                                            .accessibilityHint("Double tap to disconnect from \(service.displayName)")
                                        } else {
                                            ServiceButton(title: NSLocalizedString("connect_button", comment: "Connect service"), isActive: false) {
                                                Task {
                                                    await authViewModel.conectaPlataformas(service: service)
                                                }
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
                                .stroke(Color.ourWhite, lineWidth: 1)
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
                                .stroke(Color.ourWhite, lineWidth: 1)
                        )
                        .cornerRadius(16)
                        .accessibilityElement(children: .contain)
                        .accessibilityLabel("About and support options")
                        
                        // MARK: About
                        Text("Follow us")
                            .font(.archivo(18, weight: .semiBold))
                            .foregroundStyle(.titleText)
                            .accessibilityAddTraits(.isHeader)
                            .accessibilityLabel("About section")
                        
                        VStack(alignment: .leading, spacing: 12) {
                            
                            VStack(spacing: 0) {
                                Button(action: {
                                    openLink("https://www.instagram.com/weaveribbons?utm_source=ig_web_button_share_sheet&igsh=aTk3MjV5ZW4zdHVj")
                                }) {
                                    HStack {
                                        Image(.instaLogo)
<<<<<<< HEAD
                                            .renderingMode(.template)
=======
>>>>>>> 27db90c (feat:[RIB-254] Adicionando o follow us do instagram)
                                            .frame(width: 22)
                                            .accessibilityHidden(true)
                                        
                                        Text(" Follow us on Instagram")
                                            .font(.archivo(16, weight: .regular))
                                        
                                        Spacer()
                                    }
                                    .foregroundStyle(.secondaryText)
                                }
                                .accessibilityLabel("Follow us on Instagram")
                                .accessibilityHint("Double tap to go to our Instagram account")
                            }
                            .padding()
                            .background(.thinMaterial)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color.ourWhite, lineWidth: 1)
                            )
                            .cornerRadius(16)
                            .accessibilityElement(children: .contain)
                            .accessibilityLabel("Follow us on Instagram")
                        }
                        
                        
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
                                .stroke(Color.ourWhite, lineWidth: 1)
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
                                .progressViewStyle(CircularProgressViewStyle(tint: .ourWhite))
                                .accessibilityLabel("Processing")
                            Text("Deleting…")
                                .foregroundColor(.ourWhite)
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
            .modifier(
                            ConfigSheetsAndAlerts(
                                authViewModel: authViewModel,
                                casualViewModel: casualViewModel,
                                configurationViewModel: configurationViewModel,
                                userRepository: userRepository,
                                showLogoutAlert: $showLogoutAlert,
                                showDeleteOptions: $showDeleteOptions,
                                showFinalDeleteAlert: $showFinalDeleteAlert,
                                deleteError: $deleteError
                            )
                        )
                        .navigationBarBackButtonHidden()
                        .onAppear {
                            authViewModel.videoViewModel.attemptAutoLogin()
                        }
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
