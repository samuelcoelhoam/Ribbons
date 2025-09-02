//
//  DeepLinkManager.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 31/08/25.
//

import Foundation

enum DeepLink {
    case invite(URL)

    init?(url: URL) {
        if url.host == "invite" {
            self = .invite(url)
        } else {
            return nil
        }
    }
}



@MainActor
class DeepLinkManager: ObservableObject {
    @Published var pendingLink: DeepLink? = nil
    
    func handle(url: URL) {
        self.pendingLink = DeepLink(url: url)
    }
}

