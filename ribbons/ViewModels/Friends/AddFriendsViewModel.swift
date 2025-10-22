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

@MainActor
class AddFriendsViewModel: ObservableObject {
    @Published var contacts: [CNContact] = []
    @Published var registeredContacts: [RegisteredContact] = []
    @Published var unregisteredContacts: [CNContact] = []
    @Published var selectedContact: CNContact? = nil
    @Published var authorizationStatus: CNAuthorizationStatus = .notDetermined

    private var registeredUsersByPhone: [String: CKRecord.ID] = [:]
    private let log = Logger()
    private let store = CNContactStore()

    init() {
        checkAuthorization()
    }

    func checkAuthorization() {
        let status = CNContactStore.authorizationStatus(for: .contacts)
        authorizationStatus = status

        switch status {
        case .authorized:
            fetchAllContacts()
            fetchRegisteredPhones()

        case .notDetermined:
            // pede permissão
            store.requestAccess(for: .contacts) { [weak self] granted, _ in
                Task { @MainActor in
                    self?.authorizationStatus = granted ? .authorized : .denied
                    if granted {
                        self?.fetchAllContacts()
                        self?.fetchRegisteredPhones()
                    }
                }
            }

        case .denied, .restricted:
            // apenas atualiza o status, sem tentar buscar
            authorizationStatus = status

        @unknown default:
            authorizationStatus = .denied
        }
    }

    func fetchAllContacts() {
        let keyArray: [CNKeyDescriptor] = [
            CNContactIdentifierKey as CNKeyDescriptor,
            CNContactGivenNameKey as CNKeyDescriptor,
            CNContactFamilyNameKey as CNKeyDescriptor,
            CNContactPhoneNumbersKey as CNKeyDescriptor,
            CNContactEmailAddressesKey as CNKeyDescriptor,
            CNContactThumbnailImageDataKey as CNKeyDescriptor,
            CNContactImageDataKey as CNKeyDescriptor
        ]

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

            self.contacts = sorted

        } catch {
            log.error("Failed to fetch contacts: \(error.localizedDescription)")
        }
    }

    func fetchRegisteredPhones() {
        let phones = contacts.compactMap { $0.phoneNumbers.first?.value.stringValue.digitsOnly() }
        guard !phones.isEmpty else { return }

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
                self.log.error("Erro ao buscar usuários: \(error.localizedDescription)")
            }
        }
    }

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
