//
//  BookPermissionView.swift
//  ribbons
//

import SwiftUI

struct BookPermissionView: View {
    @ObservedObject var bookViewModel: HardcoverAPIViewModel
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("Save your Hardcover API Key")
                    .font(.headline)
                
                Button {
                    if let copiedKey = UIPasteboard.general.string {
                        bookViewModel.apiKey = copiedKey
                        bookViewModel.saveApiKey()
                    } else {
                        bookViewModel.savedMessage = "No text found in clipboard"
                    }
                } label: {
                    Text("Save from Clipboard")
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(10)
                }
                .padding(.horizontal, 30)
                
                if let message = bookViewModel.savedMessage {
                    Text(message)
                        .foregroundColor(.green)
                        .font(.subheadline)
                }
                
                Spacer()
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
