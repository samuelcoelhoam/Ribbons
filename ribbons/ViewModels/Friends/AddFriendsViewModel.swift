//
//  AddFriendsViewModel.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 20/08/25.
//

import Foundation
import Contacts
import OSLog

class AddFriendsViewModel: ObservableObject {
    @Published var contacts: [CNContact] = []
    @Published var selectedContact: CNContact? = nil
    private let log = Logger()
    
    init() {
        Task {
            fetchAllContacts()
        }
    }
    
    func fetchAllContacts() {
        let store = CNContactStore()
        
        let keyArray = [
            CNContactIdentifierKey,
            CNContactGivenNameKey,
            CNContactFamilyNameKey,
            CNContactPhoneNumbersKey,
            CNContactEmailAddressesKey,
            CNContactThumbnailImageDataKey
        ] as [CNKeyDescriptor]
        
        let request = CNContactFetchRequest(keysToFetch: keyArray)
        
        do {
            var fetched: [CNContact] = []
            try store.enumerateContacts(with: request) { contact, _ in
                fetched.append(contact)
            }
            
            let sorted = fetched.sorted {
                let name1 = "\($0.givenName) \($0.familyName)"
                let name2 = "\($1.givenName) \($1.familyName)"
                return name1.localizedCaseInsensitiveCompare(name2) == .orderedAscending
            }
            
            DispatchQueue.main.async {
                self.contacts = sorted
            }
            
        } catch {
            log.error("\(error.localizedDescription)")
        }
    }
}
