//
//  BookPermissionView.swift
//  ribbons
//

import SwiftUI

struct BookPermissionView: View {
    @ObservedObject var bookViewModel: HardcoverAPIViewModel
    
    var body: some View {
        NavigationStack {
            ZStack {
                VStack(spacing: 20) {
                    Text("Enter your Hardcover API Key")
                        .font(.headline)
                    
                    TextField("API Key", text: $bookViewModel.apiKey)
                        .padding(.leading)
                        .frame(height: 55)
                        .font(.headline)
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(10)
                        .padding(.horizontal, 30)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                    
                    Button {
                        bookViewModel.saveApiKey()
                    } label: {
                        Text("Save API Key")
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(bookViewModel.apiKey.isEmpty ? Color.gray : Color.blue)
                            .cornerRadius(10)
                    }
                    .padding(.horizontal, 30)
                    .disabled(bookViewModel.apiKey.isEmpty)
                    
                    if let message = bookViewModel.savedMessage {
                        Text(message)
                            .foregroundColor(.green)
                            .font(.subheadline)
                    }
                    
                    Spacer()
                }
            }
            .onAppear {
                if let storedKey = UserDefaults.standard.string(forKey: "HardcoverAPIKey") {
                    bookViewModel.apiKey = storedKey
                }
            }
        }
    }
}

#Preview {
    BookPermissionView(bookViewModel: HardcoverAPIViewModel())
}
