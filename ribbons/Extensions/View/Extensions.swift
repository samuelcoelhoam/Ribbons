//
//  Extensions.swift
//  ChatApp
//
//  Created by Stephanie Diep on 2022-01-11.
//

import Foundation
import SwiftUI


enum DeleteOption: Identifiable {
    case data
    case account
    var id: Int { hashValue }
}

// Extension for adding rounded corners to specific corners
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners) )
    }
}

// Custom RoundedCorner shape used for cornerRadius extension above
struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

// MARK: - Alerts & Sheets Extracted
private extension View {
    func disconnectAlert(
        service: Binding<Service?>,
        onConfirm: @escaping (Service) -> Void
    ) -> some View {
        self.alert(item: service) { svc in
            Alert(
                title: Text("Disconnect \(svc.displayName)?"),
                message: Text("All data related to this service will be deleted. Continue?"),
                primaryButton: .destructive(Text("Disconnect")) {
                    onConfirm(svc)
                },
                secondaryButton: .cancel()
            )
        }
    }
    
    func deleteErrorAlert(isPresented: Binding<Bool>) -> some View {
        self.alert("There was an error while deleting your data/account. Try again!",
                   isPresented: isPresented) {
            Button("OK", role: .cancel) { }
        }
    }
    
    func deleteConfirmation(
        option: Binding<DeleteOption?>,
        userRepository: UserRepository,
        authViewModel: AuthViewModel,
        casualViewModel: CasualViewModel,
        configurationViewModel: ConfigurationViewModel,
        deleteError: Binding<Bool>
    ) -> some View {
        self.alert("Delete",
                   isPresented: Binding(
                       get: { option.wrappedValue != nil },
                       set: { if !$0 { option.wrappedValue = nil } }
                   )) {
            if let opt = option.wrappedValue {
                switch opt {
                case .data:
                    Button("Delete", role: .destructive) {
                        configurationViewModel.isDeletingData = true
                        userRepository.deleteAllMyData { ok in
                            configurationViewModel.isDeletingData = false
                            if !ok { deleteError.wrappedValue = true }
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
                                deleteError.wrappedValue = true
                            }
                        }
                    }
                    Button("Cancel", role: .cancel) {}
                }
            }
        } message: {
            if let opt = option.wrappedValue {
                switch opt {
                case .data:
                    Text("This will permanently remove all your interests and matches. Are you sure?")
                case .account:
                    Text("This will permanently delete your account and all related data. Are you absolutely sure?")
                }
            }
        }
    }
    
    func deleteOptionsDialog(
        isPresented: Binding<Bool>,
        onSelect: @escaping (DeleteOption) -> Void   // 👈 corrigido
    ) -> some View {
        self.confirmationDialog("Delete Options",
                                isPresented: isPresented,
                                titleVisibility: .visible) {
            Button("Delete only my data") {
                onSelect(.data)
            }
            Button("Delete my account") {
                onSelect(.account)
            }
            Button("Cancel", role: .cancel) {}
        }
    }
    
    func connectionSheets(
        service: Binding<Service?>,
        showYouTube: Binding<Bool>
    ) -> some View {
        self
            .sheet(item: service) { svc in
                ConnectionView(service: svc)
            }
            .sheet(isPresented: showYouTube) {
                WebView(URL(string: "https://myaccount.google.com/permissions")!)
            }
    }
}
