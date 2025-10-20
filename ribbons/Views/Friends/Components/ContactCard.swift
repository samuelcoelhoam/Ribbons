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
    var onSendInvite: (() -> Void)?
    
    var body: some View {
        ZStack {
            HStack {

                if let imageData = contact.imageData,
                   let uiImage = UIImage(data: imageData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .frame(width: 40, height: 40)
                        .clipShape(Circle())
                } else {
                    Image(systemName: symbolForContactLetter(contact))
                        .resizable()
                        .frame(width: 40, height: 40)
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(.secondaryText, .ourWhite)
                }
                
                VStack(alignment: .leading) {
                    Text("\(contact.givenName) \(contact.familyName)")
                        .font(.archivo(18, weight: .medium))
                        .foregroundColor(.secondaryText)
                        .multilineTextAlignment(.leading)
                        .lineLimit(1)
                }
                Spacer()
                

                Button {
                    onSendInvite?()
                } label: {
                    Image(systemName: "paperplane.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(.accent)
                }
                .padding(.trailing)
            }
            .padding()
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
