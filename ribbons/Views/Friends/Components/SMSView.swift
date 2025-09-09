//
//  SMSView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 20/08/25.
//

import SwiftUI
import Contacts
import MessageUI

struct SMSView: UIViewControllerRepresentable {
    @Environment(\.presentationMode) var presentation
    
    var recipients: [String]
    var bodyText: String
    var onSend: (() -> Void)? = nil   // ← novo
    
    func makeUIViewController(context: Context) -> MFMessageComposeViewController {
        let vc = MFMessageComposeViewController()
        vc.messageComposeDelegate = context.coordinator
        vc.recipients = recipients
        vc.body = bodyText
        return vc
    }

    func updateUIViewController(_ uiViewController: MFMessageComposeViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        return Coordinator(parent: self)
    }
    
    class Coordinator: NSObject, MFMessageComposeViewControllerDelegate {
        var parent: SMSView
        init(parent: SMSView) { self.parent = parent }
        
        func messageComposeViewController(_ controller: MFMessageComposeViewController,
                                          didFinishWith result: MessageComposeResult) {
            if result == .sent {
                parent.onSend?()
            }
            parent.presentation.wrappedValue.dismiss()
        }
    }
}
