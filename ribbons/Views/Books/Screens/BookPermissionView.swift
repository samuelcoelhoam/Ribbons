//
//  BookPermissionView.swift
//  ribbons
//

import SwiftUI

struct BookPermissionView: View {
    @StateObject var hardcoverVM = HardcoverAPIViewModel()
    @State private var navigateToExplore = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                VStack(spacing: 20) {
                    Text("Enter your Hardcover API Key")
                        .font(.headline)
                    
                    TextField("API Key", text: $hardcoverVM.apiKey)
                        .padding(.leading)
                        .frame(height: 55)
                        .font(.headline)
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(10)
                        .padding(.horizontal, 30)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                    
                    Button {
                        hardcoverVM.saveApiKey()
                        navigateToExplore = true
                    } label: {
                        Text("Save API Key")
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(hardcoverVM.apiKey.isEmpty ? Color.gray : Color.blue)
                            .cornerRadius(10)
                    }
                    .padding(.horizontal, 30)
                    .disabled(hardcoverVM.apiKey.isEmpty)
                    
                    if let message = hardcoverVM.savedMessage {
                        Text(message)
                            .foregroundColor(.green)
                            .font(.subheadline)
                    }
                    
                    Spacer()
                }
                .navigationDestination(isPresented: $navigateToExplore) {
                        ExploreView()
                }
            }
            .onAppear {
                if let storedKey = UserDefaults.standard.string(forKey: "HardcoverAPIKey") {
                    hardcoverVM.apiKey = storedKey
                }
            }
        }
    }
}

#Preview {
    BookPermissionView()
}
