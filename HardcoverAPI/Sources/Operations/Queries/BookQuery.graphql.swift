// @generated
// This file was automatically generated and should not be edited.

@_exported import ApolloAPI

public class BookQuery: GraphQLQuery {
  public static let operationName: String = "BookQuery"
  public static let operationDocument: ApolloAPI.OperationDocument = .init(
    definition: .init(
      #"query BookQuery { me { __typename user_books(where: { status_id: { _in: [1, 2, 3] } }) { __typename book { __typename title id image { __typename url } contributions { __typename author { __typename name } } } } } }"#
    ))

  public init() {}

  public struct Data: HardcoverAPI.SelectionSet {
    public let __data: DataDict
    public init(_dataDict: DataDict) { __data = _dataDict }

    public static var __parentType: any ApolloAPI.ParentType { HardcoverAPI.Objects.Query_root }
    public static var __selections: [ApolloAPI.Selection] { [
      .field("me", [Me].self),
    ] }

    /// execute function "me" which returns "users"
    public var me: [Me] { __data["me"] }

    /// Me
    ///
    /// Parent Type: `Users`
    public struct Me: HardcoverAPI.SelectionSet {
      public let __data: DataDict
      public init(_dataDict: DataDict) { __data = _dataDict }

      public static var __parentType: any ApolloAPI.ParentType { HardcoverAPI.Objects.Users }
      public static var __selections: [ApolloAPI.Selection] { [
        .field("__typename", String.self),
        .field("user_books", [User_book].self, arguments: ["where": ["status_id": ["_in": [1, 2, 3]]]]),
      ] }

      /// An array relationship
      public var user_books: [User_book] { __data["user_books"] }

      /// Me.User_book
      ///
      /// Parent Type: `User_books`
      public struct User_book: HardcoverAPI.SelectionSet {
        public let __data: DataDict
        public init(_dataDict: DataDict) { __data = _dataDict }

        public static var __parentType: any ApolloAPI.ParentType { HardcoverAPI.Objects.User_books }
        public static var __selections: [ApolloAPI.Selection] { [
          .field("__typename", String.self),
          .field("book", Book.self),
        ] }

        /// An object relationship
        public var book: Book { __data["book"] }

        /// Me.User_book.Book
        ///
        /// Parent Type: `Books`
        public struct Book: HardcoverAPI.SelectionSet {
          public let __data: DataDict
          public init(_dataDict: DataDict) { __data = _dataDict }

          public static var __parentType: any ApolloAPI.ParentType { HardcoverAPI.Objects.Books }
          public static var __selections: [ApolloAPI.Selection] { [
            .field("__typename", String.self),
            .field("title", String?.self),
            .field("id", Int.self),
            .field("image", Image?.self),
            .field("contributions", [Contribution].self),
          ] }

          public var title: String? { __data["title"] }
          public var id: Int { __data["id"] }
          /// An object relationship
          public var image: Image? { __data["image"] }
          /// An array relationship
          public var contributions: [Contribution] { __data["contributions"] }

          /// Me.User_book.Book.Image
          ///
          /// Parent Type: `Images`
          public struct Image: HardcoverAPI.SelectionSet {
            public let __data: DataDict
            public init(_dataDict: DataDict) { __data = _dataDict }

            public static var __parentType: any ApolloAPI.ParentType { HardcoverAPI.Objects.Images }
            public static var __selections: [ApolloAPI.Selection] { [
              .field("__typename", String.self),
              .field("url", String?.self),
            ] }

            public var url: String? { __data["url"] }
          }

          /// Me.User_book.Book.Contribution
          ///
          /// Parent Type: `Contributions`
          public struct Contribution: HardcoverAPI.SelectionSet {
            public let __data: DataDict
            public init(_dataDict: DataDict) { __data = _dataDict }

            public static var __parentType: any ApolloAPI.ParentType { HardcoverAPI.Objects.Contributions }
            public static var __selections: [ApolloAPI.Selection] { [
              .field("__typename", String.self),
              .field("author", Author?.self),
            ] }

            /// An object relationship
            public var author: Author? { __data["author"] }

            /// Me.User_book.Book.Contribution.Author
            ///
            /// Parent Type: `Authors`
            public struct Author: HardcoverAPI.SelectionSet {
              public let __data: DataDict
              public init(_dataDict: DataDict) { __data = _dataDict }

              public static var __parentType: any ApolloAPI.ParentType { HardcoverAPI.Objects.Authors }
              public static var __selections: [ApolloAPI.Selection] { [
                .field("__typename", String.self),
                .field("name", String.self),
              ] }

              public var name: String { __data["name"] }
            }
          }
        }
      }
    }
  }
}
