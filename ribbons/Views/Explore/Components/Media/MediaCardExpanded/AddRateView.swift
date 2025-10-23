//
//  AddRateView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 15/10/25.
//

import SwiftUI

struct AddRateView: View {
    @Binding var item: MediaItem
    @Binding var editingRating : Bool
    @EnvironmentObject var userRepository: UserRepository
    @EnvironmentObject var exploreViewModel: ExploreViewModel
    @State var rate: Int = 0
    
    var body: some View {
        VStack(alignment: .center, spacing: 20) {
            HStack(alignment: .firstTextBaseline) {
                
                Spacer()
                let name = item.displayName ?? "Unknown"
                (
                    Text("What do you think about ")
                        .font(.archivo(16, weight: .regular))
                        .foregroundStyle(.secondaryText)
                    +
                    Text(verbatim: "\(name)?")
                        .font(.archivo(16, weight: .bold))
                        .foregroundStyle(.accent)
                )
                .multilineTextAlignment(.center)
                .lineLimit(3)
                
                Spacer()
            }
            HStack {
                ForEach(0..<5, id: \.self) { index in
                    HStack {
                        Button {
                            saveRate(index+1)
                            rate = index+1
                        } label: {
                            Text("⭐")
                                .opacity(0.3)
                                .font(.system(size: 32))
                                .padding(2)
                        }
                        .sensoryFeedback(.success, trigger: rate)
                    }
                }
            }
        }
        .padding(15)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.offWhite.opacity(0.3))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(.offWhite, lineWidth: 1)
        )
    }
    
    private func saveRate(_ rating: Int) {
        userRepository.updateRating(for:  item as! InterestItem, rating: rating) { success in
            if success {
                item.rate = rating
                editingRating = false
                exploreViewModel.rain(emoji: "⭐")
            }
        }
    }
}
