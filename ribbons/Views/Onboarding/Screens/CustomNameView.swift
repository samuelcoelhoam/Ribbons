//
//  CustomNameView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 15/08/25.
//

import SwiftUI

struct CustomNameView: View {
    @ObservedObject var authViewModel: AuthViewModel
    @State private var name: String = ""
    @State private var isLoading = false
    @State private var navigateToPhoto = false
    @State private var showErrorAlert = false
    
    var body: some View {
        NavigationStack {
            
            
            VStack {
                Spacer()
                
                Text("What's your name?")
                    .font(.title)
                    .bold()
                    .padding(.bottom, 20)
                
                TextField("Enter your name", text: $name)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding(.horizontal, 24)
                    .autocapitalization(.words)
                    .disableAutocorrection(true)
                
                Spacer()
                
                
                Button(action: {
                    isLoading = true
                    authViewModel.saveNameAndProceed(name) { success in
                        isLoading = false
                        if success {
                            navigateToPhoto = true
                        } else {
                            showErrorAlert = true
                        }
                    }
                }) {
                    Text(isLoading ? "Saving..." : "Next")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(name.isEmpty || isLoading ? Color.gray.opacity(0.5) : Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                        .padding(.horizontal, 24)
                }
                .disabled(name.isEmpty || isLoading)
                .padding(.bottom, 20)
            }
            .navigationBarBackButtonHidden(true)
            .navigationDestination(isPresented: $navigateToPhoto) {
                CustomProfilePicView(authViewModel: authViewModel)
            }
            .alert("Error", isPresented: $showErrorAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Unable to save your name. Please try again.")
            }
        }
    }
}

#Preview {
    NavigationView {
        CustomNameView(authViewModel: AuthViewModel())
    }
}
