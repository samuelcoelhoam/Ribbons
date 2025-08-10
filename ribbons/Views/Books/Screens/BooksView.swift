//
//  BooksView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 09/08/25.
//

import SwiftUI

struct BooksView: View {
    
    @StateObject var vm = BooksViewModel(bookService: ISBNdbService.shared)
    @State private var inputWord: String = ""
    
    
    var body: some View {
        NavigationStack{
            TextField("Enter a Word", text: $vm.input)
                .padding(.leading)
                .frame(height: 55)
                .font(.headline)
                .background(Color(.secondarySystemBackground))
                .cornerRadius(10)
                .padding(30)
            
            
            ScrollView {
                withAnimation {
                    LazyVStack(alignment: .leading) {
                        ForEach(vm.books, id: \.id) { book in
                            BookCard(book: book)
                                .onAppear() {
                                    print(book.image ?? "Sem thumbnail")
                                }
                        }
                    }
                }
            }
        }
    }
}
#Preview {
    BooksView()
}
