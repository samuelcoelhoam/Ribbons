//
//  ConfigurationViewModel.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 13/09/25.
//

import Foundation

class ConfigurationViewModel: ObservableObject {
    
    @Published var showDisconnectAlert: Service? = nil
    @Published var showYouTubeWebView = false
    @Published var showConnectionScreen: Service? = nil
    
    var permissionsManager = PermissionsManager()
    
    
    func handleDisconnect(service: Service) {
        showDisconnectAlert = service
    }

    func confirmDisconnect(_ service: Service) {
        switch service {
        case .appleMusic:
            if let url = URL(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(url)
            }
            permissionsManager.deleteService(service: service)
        case .youtube:
            showYouTubeWebView = true
            permissionsManager.deleteService(service: service)
        default:
            permissionsManager.deleteService(service: service)
        }
    }

    
}
