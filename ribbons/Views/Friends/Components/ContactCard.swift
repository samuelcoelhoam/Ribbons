//
//  ContactCard.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 20/08/25.
//

import SwiftUI
import Contacts
import MessageUI

struct ContactCard: View {
    let contact: CNContact
    
    
    var body: some View {
        HStack {
            if let imageData = contact.thumbnailImageData,
               let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .frame(width: 40, height: 40)
                    .clipShape(Circle())
            } else {
                Image(systemName: symbolForContactLetter(contact))
                    .resizable()
                    .frame(width: 40, height: 40)
                    .foregroundColor(.gray)
            }

            VStack(alignment: .leading) {
                Text("\(contact.givenName) \(contact.familyName)")
                    .font(.headline)
                if let phone = contact.phoneNumbers.first?.value.stringValue {
                    Text(phone)
                        .foregroundColor(.gray)
                        .font(.caption)
                }
            }
            Spacer()
        }
    }
    
    
    func symbolForContactLetter(_ contact: CNContact) -> String {
        guard let firstChar = contact.givenName.lowercased().first else {
            return "person.crop.circle.fill"
        }
        
        let letter = String(firstChar)
        
        if ("a"..."z").contains(letter) {
            return "\(letter).circle.fill"
        } else {
            return "person.crop.circle.fill"
        }
    }
}

