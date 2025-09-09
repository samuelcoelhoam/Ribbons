//
//  AddFriendsViewModel.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 20/08/25.
//

import Foundation
import Contacts
import OSLog
import CloudKit
 

class AddFriendsViewModel: ObservableObject {
    @Published var contacts: [CNContact] = []
    @Published var registeredContacts: [RegisteredContact] = []
    @Published var unregisteredContacts: [CNContact] = []
    private var registeredUsersByPhone: [String: CKRecord.ID] = [:]
    @Published var selectedContact: CNContact? = nil
  
    
    private var registeredPhones: Set<String> = []
    private let log = Logger()
    
    init() {
        Task {
            fetchAllContacts()
            fetchRegisteredPhones() 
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
            CNContactThumbnailImageDataKey,
            CNContactImageDataKey
            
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


     //ver quais dos seus contatos já ta na app (CloudKit)
    func fetchRegisteredPhones() {
        let phones = contacts.compactMap { $0.phoneNumbers.first?.value.stringValue.digitsOnly() }
        let predicate = NSPredicate(format: "phoneNumber IN %@", phones)
        CloudKitService.shared.fetch(recordType: "User", predicate: predicate) { result in
            switch result {
            case .success(let records):
                self.registeredUsersByPhone = Dictionary(uniqueKeysWithValues: records.compactMap { record in
                    if let phone = record["phoneNumber"] as? String {
                        return (phone, record.recordID)
                    }
                    return nil
                })
                self.splitContacts()
            case .failure(let error):
                print("Erro ao buscar usuários:", error)
            }
        }
    }
    
    //separar os contatos de quem já ta no app e de quem não tá
    func splitContacts() {
        var registered: [RegisteredContact] = []
        var unregistered: [CNContact] = []
        
        for contact in contacts {

            let phones = contact.phoneNumbers
                .map { $0.value.stringValue.normalizePhone() }
            

            if let match = phones.first(where: { registeredUsersByPhone[$0] != nil }),
               let recordID = registeredUsersByPhone[match] {
                registered.append(RegisteredContact(contact: contact, userRecordID: recordID))
            } else {
                unregistered.append(contact)
            }
        }
        
        self.registeredContacts = registered
        self.unregisteredContacts = unregistered
    }


}
