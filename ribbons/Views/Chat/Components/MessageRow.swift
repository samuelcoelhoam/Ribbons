//
//  MessageRow.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 11/09/25.
//

import SwiftUI
import CloudKit

struct MessageRow: View {
    let message: Message
    let currentUser: String
    
    @State private var loadedImage: UIImage?
    
    private var isCurrentUser: Bool {
        message.senderId == currentUser
    }
    
    var body: some View {
        HStack {
            if isCurrentUser { Spacer() }
            
            if message.type == .photo {
                if let image = loadedImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 150, height: 150)
                        .clipped()
                        .cornerRadius(12)
                } else {
                    ProgressView()
                        .frame(width: 150, height: 150)
                        .onAppear {
                            fetchPhoto()
                        }
                }
            } else {
                Text(message.text)
                    .padding(10)
                    .background(
                        RoundedRectangle(cornerRadius: 15)
                            .fill(isCurrentUser ? Color.blue.opacity(0.8) : Color.gray.opacity(0.2))
                    )
                    .foregroundColor(isCurrentUser ? .white : .black)
            }
            
            if !isCurrentUser { Spacer() }
        }
        .padding(.horizontal)
        .padding(.vertical, 2)
    }
    
    private func fetchPhoto() {
        guard let recordName = message.mediaURL else { return }
        let recordID = CKRecord.ID(recordName: recordName)
        let predicate = NSPredicate(format: "recordID == %@", recordID)
        
        CloudKitService.shared.fetch(
            recordType: "Photo",
            predicate: predicate
        ) { result in
            switch result {
            case .success(let records):
                if let record = records.first,
                   let asset = record["file"] as? CKAsset,
                   let fileURL = asset.fileURL,
                   let data = try? Data(contentsOf: fileURL),
                   let image = UIImage(data: data) {
                    
                    DispatchQueue.main.async {
                        self.loadedImage = image
                    }
                } else {
                    print("⚠️ Nenhuma foto encontrada para recordName: \(recordName)")
                }
                
            case .failure(let error):
                print("Erro ao carregar foto: \(error.localizedDescription)")
            }
        }
    }
}
