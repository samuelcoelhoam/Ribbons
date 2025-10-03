//
//  BookModel.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 09/08/25.
//

import Foundation
import HardcoverAPI

typealias Bookish = BookQuery.Data.Me.User_book.Book

struct OpenLibraryResponse: Decodable {
    let docs: [BookDoc]
}

struct BookDoc: Decodable, Identifiable {
    let key: String
    let title: String
    let author_name: [String]?
    let cover_i: Int?
    
    var id: String { key }
    
    var coverURL: URL? {
        guard let coverID = cover_i else { return nil }
        return URL(string: "https://covers.openlibrary.org/b/id/\(coverID)-L.jpg")
    }
    
    var link: String? {
        return "https://openlibrary.org\(key)"
    }

}

struct GoogleBookResponse: Decodable {
    var items: [BookItem]?
    
}

struct BookItem: Decodable, Identifiable {
    let id: String
    
    let volumeInfo: BookInfo
    
    enum CodingKeys: String, CodingKey {
        case id
        case volumeInfo = "volumeInfo"
    }
}

struct BookInfo: Decodable {
    let title: String
    let subtitle: String?
    let authors: [String]?
    let publishedDate: String?
    let pageCound: Int?
    let language: String?
    let description: String?
    let imageLinks: ImageLinks?
    
}

struct ImageLinks: Codable {
    let smallThumbnail: String?
    let thumbnail: String?
    
    var secureThumbnailURL: URL? {
        guard let urlString = thumbnail else { return nil }
        let httpsString = urlString.replacingOccurrences(of: "http://", with: "https://")
        return URL(string: httpsString)
    }
}

struct ISBNdbSearchResponse: Decodable {
    let books: [BookFromAPI]?
}

struct BookFromAPI: Decodable, Identifiable {
    var id = UUID()
    let title: String?
    let isbn: String?
    let authors: [String]?
    let image: String? 
    
    var imageURL: URL? {
        guard let image = image else { return nil }
        return URL(string: image)
    }
    
    private enum CodingKeys: String, CodingKey {
        case title, isbn, authors, image
    }
}


struct Book: Identifiable {
    var id = UUID().uuidString
    var title: String?
    var authors: [String]?
    var imageURL: String?
    var service: Service?
    var comment: String?
    var link: String?
}

protocol BookProtocol {
    var id: String { get }
    var title: String? { get }
    var authors: [String]? { get }
    var coverImageURL: URL? { get }
}
