//
//  ISBNdb+Book.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 11/08/25.
//

import Foundation
import HardcoverAPI

extension Book {
    init(from apiBook: BookFromAPI) {
        self.id = apiBook.id.uuidString
        self.title = apiBook.title
        self.authors = apiBook.authors
        self.imageURL = apiBook.imageURL?.absoluteString
        self.service = .hardcover
    }
}

extension Book {
    init(from hardcoverBook: BookQuery.Data.Me.User_book.Book) {
        self.title = hardcoverBook.title
        self.authors = hardcoverBook.contributions.compactMap { $0.author?.name }
        self.imageURL = hardcoverBook.image?.url
        if let bookId = hardcoverBook.i {
            self.link = "https://hardcover.app/book/\(bookId)"
        } else {
            self.link = nil
        }
        
        self.service = .hardcover
    }
}

