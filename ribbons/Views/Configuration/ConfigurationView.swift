//
//  ConfigurationView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 13/09/25.
//

import SwiftUI
import WebKit

struct ConfigurationView: View {
    @ObservedObject var configurationViewModel = ConfigurationViewModel()
    var services: [Service] = [.appleMusic, .steam, .hardcover, .youtube]
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(services, id: \.self) { service in
                    HStack {
                        Image(systemName: service.iconName)
                            .frame(width: 30)
                        
                        Text(service.displayName)
                        
                        Spacer()
                        
                        if service.isConnected {
                            Button("Desconectar") {
                                configurationViewModel.handleDisconnect(service: service)
                            }
                            .foregroundColor(.red)
                        } else {
                            Button("Conectar") {
                                configurationViewModel.showConnectionScreen = service
                            }
                        }
                    }
                }
            }
            .navigationTitle("Serviços")
            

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
            

            .sheet(item: $configurationViewModel.showConnectionScreen) { service in
                ConnectionView(service: service)
            }
            

            .sheet(isPresented: $configurationViewModel.showYouTubeWebView) {
                WebView(URL(string: "https://myaccount.google.com/permissions")!)
            }
        }
    }
}

#Preview {
    ConfigurationView()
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
